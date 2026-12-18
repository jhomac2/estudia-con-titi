"""Core logic for generating and verifying offline TITI licenses."""

from __future__ import annotations

import base64
from dataclasses import asdict, dataclass
from datetime import date, datetime, timedelta, timezone
import json
from pathlib import Path
import re

from ed25519_pure import generate_seed, public_key_from_seed, sign, verify

TOKEN_PREFIX = "TITI1"
BASE_DIR = Path(__file__).resolve().parent
KEYS_FILE = BASE_DIR / "claves" / "titi_keys.json"
REGISTRY_FILE = BASE_DIR / "registro_licencias.json"

DEVICE_ID_RE = re.compile(r"^[A-Z0-9]{4,32}(?:-[A-Z0-9]{4,32})*$")


def _b64url_encode(data: bytes) -> str:
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode("ascii")


def _b64url_decode(text: str) -> bytes:
    padding = "=" * ((4 - len(text) % 4) % 4)
    return base64.urlsafe_b64decode(text + padding)


def normalize_device_id(device_id: str) -> str:
    cleaned = device_id.strip().upper()
    if not DEVICE_ID_RE.match(cleaned):
        raise ValueError(
            "ID de dispositivo inválido. Usa el código tal como aparece en la app TITI (ej. TITI-4F8A-9C21)."
        )
    return cleaned


@dataclass(frozen=True)
class KeyPair:
    seed_hex: str
    public_key_hex: str
    public_key_b64: str


def ensure_keypair(keys_file: Path = KEYS_FILE) -> KeyPair:
    """Load existing Ed25519 keypair or create and save a new one locally."""
    if keys_file.exists():
        data = json.loads(keys_file.read_text(encoding="utf-8"))
        return KeyPair(
            seed_hex=data["seed_hex"],
            public_key_hex=data["public_key_hex"],
            public_key_b64=data["public_key_b64"],
        )

    seed = generate_seed()
    pub = public_key_from_seed(seed)
    pair = KeyPair(
        seed_hex=seed.hex(),
        public_key_hex=pub.hex(),
        public_key_b64=base64.b64encode(pub).decode("ascii"),
    )
    keys_file.parent.mkdir(parents=True, exist_ok=True)
    keys_file.write_text(json.dumps(asdict(pair), indent=2), encoding="utf-8")
    return pair


def build_license_token(
    *,
    seed_hex: str,
    device_id: str,
    expiry_date: date,
    issued_date: date | None = None,
    plan_label: str = "Plan Mensual",
) -> str:
    """Create a signed offline TITI license token bound to device_id and expiry_date."""
    norm_device = normalize_device_id(device_id)
    issued = issued_date or datetime.now(timezone.utc).date()
    if expiry_date < issued:
        raise ValueError("La fecha de vencimiento no puede ser anterior a la fecha de emisión.")

    payload = {
        "d": norm_device,
        "e": expiry_date.isoformat(),
        "i": issued.isoformat(),
        "p": plan_label.strip() or "TITI Pro",
        "v": 1,
    }
    payload_bytes = json.dumps(payload, separators=(",", ":"), sort_keys=True).encode("utf-8")
    signature = sign(bytes.fromhex(seed_hex), payload_bytes)
    return f"{TOKEN_PREFIX}.{_b64url_encode(payload_bytes)}.{_b64url_encode(signature)}"


def verify_license_token(
    *,
    token: str,
    public_key_hex: str,
    expected_device_id: str,
    current_date: date | None = None,
) -> tuple[bool, str, dict | None]:
    """Verify a TITI license token offline against signature, device ID, and date."""
    parts = token.strip().split(".")
    if len(parts) != 3 or parts[0] != TOKEN_PREFIX:
        return False, "Formato de licencia inválido.", None

    try:
        payload_bytes = _b64url_decode(parts[1])
        signature = _b64url_decode(parts[2])
        payload = json.loads(payload_bytes.decode("utf-8"))
    except Exception:
        return False, "No se pudo leer el contenido de la licencia.", None

    pub = bytes.fromhex(public_key_hex)
    if not verify(pub, payload_bytes, signature):
        return False, "Firma digital inválida o licencia alterada.", None

    try:
        norm_expected = normalize_device_id(expected_device_id)
    except ValueError as exc:
        return False, str(exc), None

    if payload.get("d") != norm_expected:
        return False, "Esta licencia pertenece a otro dispositivo.", payload

    try:
        expiry = date.fromisoformat(payload["e"])
    except Exception:
        return False, "Fecha de vencimiento inválida en la licencia.", payload

    today = current_date or datetime.now(timezone.utc).date()
    if today > expiry:
        return False, f"Licencia vencida el {expiry.isoformat()}.", payload

    days_left = (expiry - today).days
    return True, f"Licencia válida ({days_left} días restantes, vence {expiry.isoformat()}).", payload


def load_registry(registry_file: Path = REGISTRY_FILE) -> list[dict]:
    if not registry_file.exists():
        return []
    try:
        data = json.loads(registry_file.read_text(encoding="utf-8"))
        return data if isinstance(data, list) else []
    except Exception:
        return []


def append_registry_entry(entry: dict, registry_file: Path = REGISTRY_FILE) -> list[dict]:
    records = load_registry(registry_file)
    records.insert(0, entry)
    registry_file.write_text(json.dumps(records, indent=2, ensure_ascii=False), encoding="utf-8")
    return records


def compute_expiry_from_days(days: int, start_date: date | None = None) -> date:
    if days <= 0:
        raise ValueError("La duración en días debe ser mayor a 0.")
    base = start_date or date.today()
    return base + timedelta(days=days)
