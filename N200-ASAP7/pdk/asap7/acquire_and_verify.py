
#!/usr/bin/env python3
"""
AINeuronX N200-ASAP7
ASAP7 v1.7 Controlled Acquisition and Integrity Audit

This script:
- Clones the official upstream repository.
- Initializes recursive submodules.
- Records the complete upstream commit.
- Checks expected PDK components.
- Generates SHA-256 checksums.
- Records file inventory.
- Records submodule revisions.
- Generates an acquisition audit report.

All operations are isolated inside N200-ASAP7.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path


PROJECT_ROOT = Path(__file__).resolve().parents[3]

PDK_ROOT = PROJECT_ROOT / "pdk" / "asap7"
UPSTREAM_DIR = PDK_ROOT / "upstream"

REPORT_DIR = PROJECT_ROOT / "reports" / "pdk_provenance"

UPSTREAM_URL = (
    "https://github.com/The-OpenROAD-Project/asap7.git"
)

EXPECTED_COMPONENTS = [
    "asap7_pdk_r1p7",
    "asap7_sram_0p0",
    "asap7sc6t_26",
    "asap7sc7p5t_27",
    "asap7sc7p5t_28",
]

MANIFEST_PATH = (
    PROJECT_ROOT
    / "pdk"
    / "manifests"
    / "ASAP7_V1_7_PROVENANCE_MANIFEST.json"
)


def execute(command, cwd=None):
    result = subprocess.run(
        command,
        cwd=cwd,
        text=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
    )

    if result.returncode != 0:
        raise RuntimeError(
            f"Command failed: {' '.join(map(str, command))}\n"
            f"{result.stderr}"
        )

    return result.stdout.strip()


def ensure_git_available():
    execute(["git", "--version"])


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()

    with path.open("rb") as file:
        for block in iter(
            lambda: file.read(1024 * 1024),
            b"",
        ):
            digest.update(block)

    return digest.hexdigest()


def generate_inventory(root: Path):
    inventory = []
    checksums = []

    for path in sorted(root.rglob("*")):
        relative = path.relative_to(root)

        if ".git" in relative.parts:
            continue

        if path.is_symlink():
            inventory.append({
                "path": relative.as_posix(),
                "type": "symlink",
                "target": str(path.readlink()),
            })
            continue

        if not path.is_file():
            continue

        checksum = sha256_file(path)

        inventory.append({
            "path": relative.as_posix(),
            "type": "file",
            "size_bytes": path.stat().st_size,
            "sha256": checksum,
        })

        checksums.append(
            f"{checksum}  {relative.as_posix()}"
        )

    return inventory, checksums


def acquire_repository():
    if UPSTREAM_DIR.exists():
        raise RuntimeError(
            "Upstream directory already exists. "
            "Refusing to overwrite or modify existing data. "
            "Inspect it manually before continuing."
        )

    UPSTREAM_DIR.parent.mkdir(
        parents=True,
        exist_ok=True,
    )

    execute([
        "git",
        "clone",
        "--recurse-submodules",
        UPSTREAM_URL,
        str(UPSTREAM_DIR),
    ])

    execute(
        [
            "git",
            "submodule",
            "update",
            "--init",
            "--recursive",
        ],
        cwd=UPSTREAM_DIR,
    )


def verify_repository():
    commit = execute(
        ["git", "rev-parse", "HEAD"],
        cwd=UPSTREAM_DIR,
    )

    tree = execute(
        ["git", "rev-parse", "HEAD^{tree}"],
        cwd=UPSTREAM_DIR,
    )

    remote = execute(
        ["git", "remote", "get-url", "origin"],
        cwd=UPSTREAM_DIR,
    )

    if remote.rstrip("/") != UPSTREAM_URL.removesuffix(".git"):
        raise RuntimeError(
            f"Unexpected upstream remote: {remote}"
        )

    readme = UPSTREAM_DIR / "README.md"

    if not readme.is_file():
        raise RuntimeError("Upstream README.md is missing.")

    readme_content = readme.read_text(
        encoding="utf-8"
    )

    version_confirmed = (
        "Current Version: 1.7" in readme_content
    )

    if not version_confirmed:
        raise RuntimeError(
            "ASAP7 version 1.7 was not confirmed "
            "in the upstream README."
        )

    component_results = {}

    for component in EXPECTED_COMPONENTS:
        component_path = UPSTREAM_DIR / component

        component_results[component] = (
            component_path.is_dir()
            and any(component_path.iterdir())
        )

    return {
        "commit": commit,
        "tree": tree,
        "remote": remote,
        "version_confirmed": version_confirmed,
        "components": component_results,
    }


def verify_submodules():
    output = execute(
        [
            "git",
            "submodule",
            "status",
            "--recursive",
        ],
        cwd=UPSTREAM_DIR,
    )

    lines = output.splitlines()

    if not lines:
        raise RuntimeError(
            "No submodule revisions were returned."
        )

    records = []

    for line in lines:
        status = line[0]
        parts = line[1:].split()

        if len(parts) < 2:
            raise RuntimeError(
                f"Invalid submodule record: {line}"
            )

        commit = parts[0]
        path = parts[1]

        records.append({
            "path": path,
            "commit": commit,
            "status": status,
            "verified": status == " ",
        })

    if any(not item["verified"] for item in records):
        raise RuntimeError(
            "A submodule is uninitialized, mismatched "
            "or conflicted."
        )

    return records, output


def verify_clean_repository():
    status = execute(
        [
            "git",
            "status",
            "--porcelain",
            "--untracked-files=all",
        ],
        cwd=UPSTREAM_DIR,
    )

    if status:
        raise RuntimeError(
            "Upstream repository contains unexpected "
            f"modifications:\n{status}"
        )

    return True


def main():
    parser = argparse.ArgumentParser(
        description=(
            "Acquire and audit ASAP7 v1.7 "
            "inside N200-ASAP7."
        )
    )

    parser.add_argument(
        "--verify-only",
        action="store_true",
        help=(
            "Audit an existing upstream checkout "
            "without downloading or modifying it."
        ),
    )

    args = parser.parse_args()

    REPORT_DIR.mkdir(
        parents=True,
        exist_ok=True,
    )

    ensure_git_available()

    if args.verify_only:
        if not UPSTREAM_DIR.is_dir():
            raise RuntimeError(
                "No existing upstream checkout found."
            )
    else:
        acquire_repository()

    repository = verify_repository()

    submodules, submodule_output = verify_submodules()

    clean = verify_clean_repository()

    inventory, checksums = generate_inventory(
        UPSTREAM_DIR
    )

    inventory_path = (
        REPORT_DIR / "ASAP7_V1_7_FILE_INVENTORY.json"
    )

    checksums_path = (
        REPORT_DIR / "ASAP7_V1_7_SHA256SUMS.txt"
    )

    submodules_path = (
        REPORT_DIR / "ASAP7_V1_7_SUBMODULE_STATUS.txt"
    )

    inventory_path.write_text(
        json.dumps(
            inventory,
            indent=2,
        ) + "\n",
        encoding="utf-8",
    )

    checksums_path.write_text(
        "\n".join(checksums) + "\n",
        encoding="utf-8",
    )

    submodules_path.write_text(
        submodule_output + "\n",
        encoding="utf-8",
    )

    components_ok = all(
        repository["components"].values()
    )

    success = (
        repository["version_confirmed"]
        and components_ok
        and clean
        and all(item["verified"] for item in submodules)
        and bool(inventory)
        and bool(checksums)
    )

    report = {
        "audit_id": "N200-ASAP7-PDK-PROVENANCE-AUDIT-001",
        "project": "AINeuronX N200-ASAP7",
        "version": "1.0.0",
        "timestamp_utc": datetime.now(
            timezone.utc
        ).isoformat(),
        "source": repository["remote"],
        "pdk_version": "1.7",
        "upstream_commit": repository["commit"],
        "upstream_tree": repository["tree"],
        "version_confirmed": repository[
            "version_confirmed"
        ],
        "components": repository["components"],
        "submodules": submodules,
        "submodule_count": len(submodules),
        "repository_clean": clean,
        "inventory_file_count": len(checksums),
        "sha256_algorithm": "SHA-256",
        "checksums_generated": bool(checksums),
        "inventory_generated": bool(inventory),
        "overall_status": (
            "ACQUIRED_AND_INTEGRITY_CHECKED"
            if success
            else "FAILED"
        ),
        "ics55_v2_modified": False,
        "ready_for_synthesis": False,
    }

    audit_path = (
        REPORT_DIR / "ASAP7_V1_7_ACQUISITION_AUDIT.json"
    )

    audit_path.write_text(
        json.dumps(
            report,
            indent=2,
        ) + "\n",
        encoding="utf-8",
    )

    print(json.dumps(report, indent=2))

    if not success:
        print(
            "\nAUDIT FAILED. Manual investigation required.",
            file=sys.stderr,
        )
        return 1

    print(
        "\nACQUISITION AND INTEGRITY CHECK COMPLETED."
    )

    print(
        "Physical-design and synthesis authorization "
        "remain pending."
    )

    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception as error:
        print(
            f"ERROR: {error}",
            file=sys.stderr,
        )
        sys.exit(1)
  
