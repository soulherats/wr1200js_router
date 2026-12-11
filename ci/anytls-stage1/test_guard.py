"""Offline synthetic fixtures; never execute the fixture ELF."""
import hashlib
from pathlib import Path
import struct
import tempfile
import unittest
from unittest.mock import patch

import guard


def fixture():
    b = bytearray(192)
    b[:7] = b"\x7fELF\x01\x01\x01"
    struct.pack_into("<HHIIIIIHHHHHH", b, 16, 2, 8, 1, 0x401000, 52, 0, 0x70001007, 52, 32, 2, 0, 0, 0)
    struct.pack_into("<8I", b, 52, 1, 0, 0x401000, 0, len(b), len(b), 5, 4)
    struct.pack_into("<8I", b, 84, 0x70000003, 144, 0, 0, 24, 24, 4, 8)
    struct.pack_into("<H6B", b, 144, 0, 32, 2, 1, 0, 0, 3)
    return b


class AbiTests(unittest.TestCase):
    def test_positive_identity_and_hash(self):
        b = fixture()
        self.assertEqual(guard.check_elf(b)["sha256"], hashlib.sha256(b).hexdigest())

    def bad(self, offset, fmt, value):
        b = fixture(); struct.pack_into(fmt, b, offset, value)
        with self.assertRaises(ValueError): guard.check_elf(b)

    def test_wrong_endianness(self): self.bad(5, "B", 2)
    def test_wrong_machine(self): self.bad(18, "<H", 62)
    def test_wrong_isa(self): self.bad(36, "<I", 0x50001007)
    def test_wrong_abi(self): self.bad(36, "<I", 0x70000027)
    def test_hardfloat(self): self.bad(151, "B", 1)
    def test_no_attribute_segment(self): self.bad(84, "<I", 0)
    def test_interpreter(self): self.bad(84, "<I", 3)
    def test_dynamic(self): self.bad(84, "<I", 2)
    def test_truncated_table(self): self.bad(44, "<H", 12)
    def test_overrun(self): self.bad(88, "<I", 190)
    def test_entry_not_executable(self): self.bad(76, "<I", 4)


class DependencyTests(unittest.TestCase):
    def test_lock_and_provider_guards(self):
        base = '[[package]]\nname="ring"\nversion="1"\nsource="registry+test"\nchecksum="one"\n'
        tree = "anytls v0.5.4\nring v1\nrustls v1\ntokio-rustls v1\n"
        for label, lock, packages, ok in [
            ("accepted", base, tree, True),
            ("version drift", base.replace('version="1"', 'version="2"'), tree, False),
            ("source drift", base.replace("registry+test", "git+test"), tree, False),
            ("checksum drift", base.replace("one", "two"), tree, False),
            ("extra backend", base, tree + "aws-lc-sys v1\n", False),
            ("missing ring", base, tree.replace("ring v1\n", ""), False),
        ]:
            with self.subTest(label=label), tempfile.TemporaryDirectory() as td:
                p = Path(td); original, effective, graph = p/"published", p/"effective", p/"tree"
                original.write_bytes(base.encode()); effective.write_bytes(lock.encode()); graph.write_bytes(packages.encode())
                with patch.object(guard, "LOCK_SHA", hashlib.sha256(original.read_bytes()).hexdigest()):
                    if ok: guard.dependencies(original, effective, graph)
                    else:
                        with self.assertRaises(ValueError): guard.dependencies(original, effective, graph)


if __name__ == "__main__":
    unittest.main()
