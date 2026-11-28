#!/usr/bin/env python3
"""Read-only exporter for RPG Maker XP / Pokémon Essentials Scripts.rxdata."""

from __future__ import annotations

import argparse
import json
import re
import sys
import zlib
from pathlib import Path

try:
    from rubymarshal.reader import load as marshal_load
except ImportError:
    print("Missing dependency: rubymarshal")
    print("Install it with: py -3 -m pip install --user rubymarshal")
    raise SystemExit(2)


def ruby_text(value: object) -> str:
    """Convert a Ruby Marshal string/value into safe display text."""
    if isinstance(value, bytes):
        return value.decode("utf-8", errors="replace")
    return str(value)


def safe_filename_part(value: str, fallback: str) -> str:
    """Make a readable Windows- and GitHub-safe filename component."""
    value = value.strip()
    value = re.sub(r"[\x00-\x1f<>:\"/\\|?*]", "_", value)
    value = re.sub(r"\s+", "_", value)
    value = value.rstrip(" .")
    value = value[:80].strip(" ._")
    if not value:
        value = fallback
    if value.upper().split(".")[0] in {
        "CON", "PRN", "AUX", "NUL",
        *(f"COM{i}" for i in range(1, 10)),
        *(f"LPT{i}" for i in range(1, 10)),
    }:
        value = "_" + value
    return value


def ask_to_overwrite(output_dir: Path, overwrite: bool) -> bool:
    if not output_dir.exists() or not any(output_dir.iterdir()):
        return True
    if overwrite:
        return True
    if not sys.stdin.isatty():
        print(f"Output folder already exists: {output_dir}")
        print("Re-run with --overwrite to replace files listed in its previous manifest.")
        return False
    answer = input(
        f"Output folder already exists:\n  {output_dir}\n"
        "Replace files from its previous export? [y/N] "
    ).strip().lower()
    return answer in {"y", "yes"}


def remove_previous_export_files(output_dir: Path) -> None:
    """Remove only files named by our previous manifest, never the whole folder."""
    manifest_path = output_dir / "manifest.json"
    if not manifest_path.is_file():
        return
    try:
        old_manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError):
        print("Warning: couldn't read the old manifest; leaving existing files in place.")
        return

    for item in old_manifest.get("scripts", []):
        filename = item.get("filename")
        if not isinstance(filename, str):
            continue
        candidate = Path(filename)
        if candidate.name != filename or candidate.suffix.lower() not in {".rb", ".txt"}:
            continue
        target = output_dir / candidate
        if target.is_file():
            target.unlink()
    manifest_path.unlink(missing_ok=True)


def export_scripts(rxdata_path: Path, output_dir: Path, overwrite: bool) -> int:
    if not rxdata_path.is_file():
        print(f"Can't find input file: {rxdata_path}")
        return 2

    if output_dir.exists() and any(output_dir.iterdir()) and not overwrite:
        if not ask_to_overwrite(output_dir, overwrite):
            print("Export cancelled; no files were changed.")
            return 2
        overwrite = True

    output_dir.mkdir(parents=True, exist_ok=True)
    if overwrite:
        remove_previous_export_files(output_dir)

    try:
        with rxdata_path.open("rb") as archive_file:
            scripts = marshal_load(archive_file)
    except Exception as exc:
        print(f"Couldn't read the Ruby Marshal archive: {exc}")
        return 1

    if not isinstance(scripts, (list, tuple)):
        print("The archive didn't contain the expected top-level Ruby Array.")
        return 1

    manifest = {
        "format": "Pokémon Essentials / RPG Maker XP Scripts.rxdata export",
        "source_file": rxdata_path.name,
        "script_count": len(scripts),
        "scripts": [],
    }

    exported = 0
    failed = 0

    for index, entry in enumerate(scripts, start=1):
        if not isinstance(entry, (list, tuple)) or len(entry) < 3:
            failed += 1
            manifest["scripts"].append({
                "archive_index": index,
                "status": "skipped",
                "reason": "Entry was not a [id, name, compressed_source] array.",
            })
            print(f"[{index}] Skipped malformed entry.")
            continue

        script_id = ruby_text(entry[0])
        script_name = ruby_text(entry[1])
        id_part = safe_filename_part(script_id, "unknown_id")
        name_part = safe_filename_part(script_name, "unnamed_script")
        filename = f"{index:04d}_ID{id_part}_{name_part}.rb"

        try:
            source = zlib.decompress(entry[2])
        except Exception as exc:
            failed += 1
            error_filename = f"{index:04d}_ID{id_part}_{name_part}.error.txt"
            (output_dir / error_filename).write_text(
                f"Could not decompress this script entry.\n{type(exc).__name__}: {exc}\n",
                encoding="utf-8",
            )
            manifest["scripts"].append({
                "archive_index": index,
                "script_id": script_id,
                "script_name": script_name,
                "filename": error_filename,
                "status": "decompression_failed",
                "error": f"{type(exc).__name__}: {exc}",
            })
            print(f"[{index}] FAILED to decompress: {script_name}")
            continue

        (output_dir / filename).write_bytes(source)
        exported += 1
        manifest["scripts"].append({
            "archive_index": index,
            "script_id": script_id,
            "script_name": script_name,
            "filename": filename,
            "source_bytes": len(source),
            "status": "exported",
        })
        print(f"[{index}] {script_name or '(unnamed)'} -> {filename}")

    (output_dir / "manifest.json").write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )

    print()
    print(f"Finished. Exported: {exported} | Failed/skipped: {failed} | Archive entries: {len(scripts)}")
    print(f"Output folder: {output_dir.resolve()}")
    print("The original Scripts.rxdata was opened read-only and was not modified.")
    return 0 if failed == 0 else 1


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Export Scripts.rxdata into individual readable .rb files without changing the archive."
    )
    parser.add_argument("rxdata", type=Path, help="Path to Scripts.rxdata")
    parser.add_argument(
        "-o", "--output", type=Path,
        help="Output folder (default: Scripts_Export beside the input file)",
    )
    parser.add_argument(
        "--overwrite", action="store_true",
        help="Replace files recorded in an existing export manifest",
    )
    args = parser.parse_args()

    output_dir = args.output or (args.rxdata.parent / "Scripts_Export")
    return export_scripts(args.rxdata, output_dir, args.overwrite)


if __name__ == "__main__":
    raise SystemExit(main())
