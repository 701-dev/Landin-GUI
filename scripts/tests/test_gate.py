"""The product's gate: its commands call each tool through a wrapper under
scripts/, and the compiler's wrapper takes refine from PATH before the
pinned environment (D-16)."""

from __future__ import annotations

import os
import shutil
import subprocess
import tempfile
import tomllib
import unittest
from pathlib import Path

from support import SOURCE

WRAPPER = SOURCE / "scripts" / "refine"


class GateCommands(unittest.TestCase):
    def test_each_command_starts_with_a_wrapper(self):
        with open(SOURCE / "process.toml", "rb") as handle:
            commands = tomllib.load(handle)["gate"]["commands"]
        tools = {command.split()[0] for command in commands}
        self.assertEqual(tools, {"scripts/py", "scripts/refine"}, commands)
        for tool in tools:
            self.assertTrue(os.access(SOURCE / tool, os.X_OK), tool)

    def test_the_product_is_built_and_tested(self):
        with open(SOURCE / "process.toml", "rb") as handle:
            commands = tomllib.load(handle)["gate"]["commands"]
        for wanted in ("scripts/refine build", "scripts/refine test", "scripts/refine fmt --check ."):
            self.assertIn(wanted, commands)


class RefineWrapper(unittest.TestCase):
    """The wrapper run with a PATH that holds only what it is given."""

    def setUp(self):
        self.bin = Path(tempfile.mkdtemp())
        self.addCleanup(shutil.rmtree, self.bin)
        # What the wrapper itself needs besides the shell's builtins.
        os.symlink(shutil.which("dirname"), self.bin / "dirname")

    def tool(self, name, text):
        path = self.bin / name
        path.write_text(f"#!/bin/sh\n{text}\n")
        path.chmod(0o755)

    def wrapper(self, *args):
        return subprocess.run(["/bin/sh", str(WRAPPER), *args], env={"PATH": str(self.bin)},
                              cwd=SOURCE, text=True, capture_output=True)

    def test_refine_on_path_is_used(self):
        self.tool("refine", 'echo "path refine: $*"')
        self.tool("nix", 'echo "nix was called" >&2; exit 9')
        result = self.wrapper("test", "--filter", "root")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout, "path refine: test --filter root\n")

    def test_the_pinned_environment_without_refine_on_path(self):
        self.tool("nix", 'echo "nix: $*"')
        result = self.wrapper("build")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout, f"nix: develop --option warn-dirty false {SOURCE} -c refine build\n")

    def test_neither_is_refused_with_where_to_get_it(self):
        result = self.wrapper("build")
        self.assertEqual(result.returncode, 127)
        self.assertIn("no refine on PATH and no nix", result.stderr)
        self.assertIn("handoff.md", result.stderr)


if __name__ == "__main__":
    unittest.main()
