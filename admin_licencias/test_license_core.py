"""Unit tests for pure-Python Ed25519 and offline TITI license core."""

from datetime import date
from pathlib import Path
import tempfile
import unittest

from ed25519_pure import public_key_from_seed, sign, verify
from license_core import (
    build_license_token,
    ensure_keypair,
    verify_license_token,
)


class TestEd25519AndLicenseCore(unittest.TestCase):
    def test_rfc8032_test_vector_1(self) -> None:
        # RFC 8032 Section 7.1 TEST 1 (empty message)
        seed = bytes.fromhex(
            "9d61b19deffd5a60ba844af492ec2cc4"
            "4449c5697b326919703bac031cae7f60"
        )
        expected_pk = bytes.fromhex(
            "d75a980182b10ab7d54bfed3c964073a"
            "0ee172f3daa62325af021a68f707511a"
        )
        expected_sig = bytes.fromhex(
            "e5564300c360ac729086e2cc806e828a"
            "84877f1eb8e5d974d873e06522490155"
            "5fb8821590a33bacc61e39701cf9b46b"
            "d25bf5f0595bbe24655141438e7a100b"
        )
        pk = public_key_from_seed(seed)
        self.assertEqual(pk, expected_pk)
        sig = sign(seed, b"")
        self.assertEqual(sig, expected_sig)
        self.assertTrue(verify(pk, b"", sig))
        self.assertFalse(verify(pk, b"x", sig))

    def test_license_lifecycle_and_tamper_resistance(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            keys_path = Path(tmp) / "claves" / "titi_keys.json"
            pair = ensure_keypair(keys_path)

            token = build_license_token(
                seed_hex=pair.seed_hex,
                device_id="titi-4f8a-9c21",
                issued_date=date(2026, 12, 17),
                expiry_date=date(2027, 1, 16),
                plan_label="Mensual",
            )

            # Valid before/on expiry
            ok, _, payload = verify_license_token(
                token=token,
                public_key_hex=pair.public_key_hex,
                expected_device_id="TITI-4F8A-9C21",
                current_date=date(2026, 12, 20),
            )
            self.assertTrue(ok)
            self.assertEqual(payload["e"], "2027-01-16")

            # Wrong device ID rejected
            ok_dev, msg_dev, _ = verify_license_token(
                token=token,
                public_key_hex=pair.public_key_hex,
                expected_device_id="TITI-9999-AAAA",
                current_date=date(2026, 12, 20),
            )
            self.assertFalse(ok_dev)
            self.assertIn("otro dispositivo", msg_dev)

            # Expired rejected
            ok_exp, msg_exp, _ = verify_license_token(
                token=token,
                public_key_hex=pair.public_key_hex,
                expected_device_id="TITI-4F8A-9C21",
                current_date=date(2027, 1, 17),
            )
            self.assertFalse(ok_exp)
            self.assertIn("vencida", msg_exp.lower())

            # Tampered token rejected
            tampered = token[:-4] + ("AAAA" if token[-4:] != "AAAA" else "BBBB")
            ok_tamper, _, _ = verify_license_token(
                token=tampered,
                public_key_hex=pair.public_key_hex,
                expected_device_id="TITI-4F8A-9C21",
                current_date=date(2026, 12, 20),
            )
            self.assertFalse(ok_tamper)


if __name__ == "__main__":
    unittest.main()
