"""
Pure-Python RFC 8032 Ed25519 signing and verification (zero third-party deps).
Used by the local Estudia con TITI Admin License Generator.
"""

from __future__ import annotations

import base64
import hashlib
import os
from typing import Tuple

_P = 2**255 - 19
_Q = 2**252 + 27742317777372353535851937790883648493
_D = -121665 * pow(121666, _P - 2, _P) % _P
_I = pow(2, (_P - 1) // 4, _P)

_GY = 4 * pow(5, _P - 2, _P) % _P
_GX = None  # initialized lazily


def _xrecover(y: int) -> int:
    xx = (y * y - 1) * pow(_D * y * y + 1, _P - 2, _P) % _P
    x = pow(xx, (_P + 3) // 8, _P)
    if (x * x - xx) % _P != 0:
        x = (x * _I) % _P
    if x % 2 != 0:
        x = _P - x
    return x


_GX = _xrecover(_GY)
_B = (_GX, _GY, 1, (_GX * _GY) % _P)


def _edwards_add(
    p1: Tuple[int, int, int, int], p2: Tuple[int, int, int, int]
) -> Tuple[int, int, int, int]:
    x1, y1, z1, t1 = p1
    x2, y2, z2, t2 = p2
    a = ((y1 - x1) * (y2 - x2)) % _P
    b = ((y1 + x1) * (y2 + x2)) % _P
    c = (2 * _D * t1 * t2) % _P
    d = (2 * z1 * z2) % _P
    e = (b - a) % _P
    f = (d - c) % _P
    g = (d + c) % _P
    h = (b + a) % _P
    return (
        (e * f) % _P,
        (g * h) % _P,
        (f * g) % _P,
        (e * h) % _P,
    )


def _scalarmult(p: Tuple[int, int, int, int], e: int) -> Tuple[int, int, int, int]:
    acc = (0, 1, 1, 0)
    addend = p
    while e > 0:
        if e & 1:
            acc = _edwards_add(acc, addend)
        addend = _edwards_add(addend, addend)
        e >>= 1
    return acc


def _encodepoint(p: Tuple[int, int, int, int]) -> bytes:
    x, y, z, _ = p
    zi = pow(z, _P - 2, _P)
    x_norm = (x * zi) % _P
    y_norm = (y * zi) % _P
    bits = y_norm | ((x_norm & 1) << 255)
    return bits.to_bytes(32, "little")


def _decodepoint(s: bytes) -> Tuple[int, int, int, int]:
    if len(s) != 32:
        raise ValueError("Invalid point length")
    y = int.from_bytes(s, "little") & ((1 << 255) - 1)
    if y >= _P:
        raise ValueError("Invalid y coordinate")
    x = _xrecover(y)
    if (x & 1) != (s[31] >> 7):
        x = _P - x
    p = (x, y, 1, (x * y) % _P)
    if not _isoncurve(p):
        raise ValueError("Point not on curve")
    return p


def _isoncurve(p: Tuple[int, int, int, int]) -> bool:
    x, y, z, _ = p
    zi = pow(z, _P - 2, _P)
    xn = (x * zi) % _P
    yn = (y * zi) % _P
    return (-xn * xn + yn * yn - 1 - _D * xn * xn * yn * yn) % _P == 0


def _hint(m: bytes) -> int:
    h = hashlib.sha512(m).digest()
    return int.from_bytes(h, "little")


def _secret_expand(seed: bytes) -> Tuple[int, bytes]:
    if len(seed) != 32:
        raise ValueError("Seed must be 32 bytes")
    h = hashlib.sha512(seed).digest()
    a = int.from_bytes(h[:32], "little")
    a &= (1 << 254) - 8
    a |= 1 << 254
    return a, h[32:]


def generate_seed() -> bytes:
    return os.urandom(32)


def public_key_from_seed(seed: bytes) -> bytes:
    a, _ = _secret_expand(seed)
    return _encodepoint(_scalarmult(_B, a))


def sign(seed: bytes, message: bytes) -> bytes:
    a, prefix = _secret_expand(seed)
    pk = _encodepoint(_scalarmult(_B, a))
    r = _hint(prefix + message) % _Q
    big_r = _encodepoint(_scalarmult(_B, r))
    k = _hint(big_r + pk + message) % _Q
    s = (r + k * a) % _Q
    return big_r + s.to_bytes(32, "little")


def verify(public_key: bytes, message: bytes, signature: bytes) -> bool:
    if len(public_key) != 32 or len(signature) != 64:
        return False
    try:
        a_pt = _decodepoint(public_key)
        r_pt = _decodepoint(signature[:32])
    except ValueError:
        return False
    s = int.from_bytes(signature[32:], "little")
    if s >= _Q:
        return False
    k = _hint(signature[:32] + public_key + message) % _Q
    left = _scalarmult(_B, s)
    right = _edwards_add(r_pt, _scalarmult(a_pt, k))
    return _encodepoint(left) == _encodepoint(right)


def b64url_encode(data: bytes) -> str:
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode("ascii")


def b64url_decode(text: str) -> bytes:
    padding = "=" * (-len(text) % 4)
    return base64.urlsafe_b64decode(text + padding)
