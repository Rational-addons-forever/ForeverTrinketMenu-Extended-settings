"""Check the public addon sources and the packager's installable ZIP."""
from __future__ import annotations

import argparse
from pathlib import Path
import re
import stat
import subprocess
import zipfile

ROOT = Path(__file__).resolve().parents[1]
BASE = "ForeverTrinketMenu-Extended-settings"
FILES = {
    BASE: ("Core.lua", "Options.lua", f"{BASE}.toc"),
    BASE + "_Ellesmere": ("Core.lua", "Bridge.lua", f"{BASE}_Ellesmere.toc"),
}


def validate(tag: str | None, archive: Path | None) -> None:
    versions: set[str] = set()
    expected: dict[str, bytes] = {}
    for folder, names in FILES.items():
        directory = ROOT / folder
        actual = {p.name for p in directory.iterdir()}
        if actual != set(names):
            raise ValueError(f"Unexpected or missing files in {folder}: {actual ^ set(names)}")
        for name in names:
            path = directory / name
            if path.is_symlink() or not path.is_file():
                raise ValueError(f"Not a regular file: {path}")
            data = path.read_bytes().replace(b"\r\n", b"\n")
            expected[f"{folder}/{name}"] = data
            if path.suffix == ".lua":
                subprocess.run(["luac", "-p", str(path)], check=True)
        toc = (directory / f"{folder}.toc").read_text()
        version = re.search(r"^## Version: (\S+)$", toc, re.MULTILINE)
        if not version or not re.fullmatch(r"\d+\.\d+\.\d+", version[1]):
            raise ValueError(f"Invalid version in {folder}")
        versions.add(version[1])
        if "## Interface: 16001" not in toc.splitlines():
            raise ValueError(f"Expected Forever interface 16001 in {folder}")
        loads = [line.strip() for line in toc.splitlines() if line.strip() and not line.startswith("#")]
        if set(loads) != {name for name in names if name.endswith(".lua")}:
            raise ValueError(f"TOC load list does not match files in {folder}")
    if len(versions) != 1:
        raise ValueError("The companion versions differ")
    if expected[f"{BASE}/Core.lua"] != expected[f"{BASE}_Ellesmere/Core.lua"]:
        raise ValueError("The shared Core.lua copies differ")
    version = versions.pop()
    if tag and tag != f"v{version}":
        raise ValueError(f"Tag {tag!r} does not match addon version v{version}")
    if archive:
        with zipfile.ZipFile(archive) as bundle:
            seen: set[str] = set()
            for item in bundle.infolist():
                if item.is_dir():
                    if item.filename not in {folder + "/" for folder in FILES}:
                        raise ValueError(f"Unexpected ZIP directory: {item.filename}")
                    continue
                if item.filename in seen or stat.S_ISLNK(item.external_attr >> 16):
                    raise ValueError(f"Duplicate or symlink ZIP entry: {item.filename}")
                seen.add(item.filename)
                data = bundle.read(item).replace(b"\r\n", b"\n")
                if item.filename in expected:
                    if data != expected[item.filename]:
                        raise ValueError(f"ZIP differs from source: {item.filename}")
                elif item.filename != f"{BASE}/CHANGELOG.md":
                    raise ValueError(f"Unexpected ZIP file: {item.filename}")
            if not set(expected) <= seen:
                raise ValueError(f"ZIP missing files: {set(expected) - seen}")
        print(f"Validated {archive}: both addon folders match source")
    print(f"Validated addon version {version}, Forever 16001, and Lua syntax")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--tag")
    parser.add_argument("--archive", type=Path)
    args = parser.parse_args()
    validate(args.tag, args.archive)
