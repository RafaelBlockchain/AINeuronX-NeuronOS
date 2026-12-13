
#!/usr/bin/env python3
"""
AINeuronX N200-ASAP7
ASAP7 PDK acquisition and provenance audit.

Version: 1.0.1

Safety policy:
- All project outputs must remain inside N200-ASAP7/.
- ICS55 V2 files and workflows are outside the scope of this script.
- Existing upstream checkouts are never reset, cleaned, or overwritten.
- Existing checkouts must have the expected remote and a clean Git state.
- Local SHA-256 values are recorded as an inventory; they are not represented
  as vendor-published or independently authenticated checksums.
- A successful acquisition does not authorize synthesis.
"""

from __future__ import annotations

import hashlib
import json
import os
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any


SCRIPT_PATH = Path(__file__).resolve()

# acquire_and_verify.py is located at:
# N200-ASAP7/pdk/asap7/acquire_and_verify.py
# parents[2] therefore resolves to N200-ASAP7/.
PROJECT_ROOT = SCRIPT_PATH.parents[2].resolve()

PDK_ROOT = (PROJECT_ROOT / "pdk" / "asap7").resolve()
UPSTREAM_DIR = (PDK_ROOT / "upstream").resolve()
MANIFEST_PATH = (
    PROJECT_ROOT / "pdk" / "manifests" /
    "ASAP7_V1_7_PROVENANCE_MANIFEST.json"
).resolve()

REPORT_DIR = (PROJECT_ROOT / "reports" / "pdk_provenance").resolve()

INVENTORY_PATH = (
    REPORT_DIR / "ASAP7_V1_7_FILE_INVENTORY.json"
).resolve()

CHECKSUM_PATH = (
    REPORT_DIR / "ASAP7_V1_7_SHA256SUMS.txt"
).resolve()

SUBMODULE_STATUS_PATH = (
    REPORT_DIR / "ASAP7_V1_7_SUBMODULE_STATUS.txt"
).resolve()

AUDIT_PATH = (
    REPORT_DIR / "ASAP7_V1_7_ACQUISITION_AUDIT.json"
).resolve()

UPSTREAM_URL = "https://github.com/The-OpenROAD-Project/asap7.git"
EXPECTED_RELEASE = "asap7_pdk_r1p7"

# Extensions used to identify actual technology/library payload.
# The check is deliberately content-based and does not assume a fixed
# directory layout in the upstream repository.
TECHNOLOGY_EXTENSIONS = {
    ".lib",
    ".lef",
    ".gds",
    ".v",
    ".vh",
    ".sv",
    ".db",
    ".sp",
    ".spi",
    ".cdl",
    ".sdf",
    ".sdc",
    ".tf",
    ".tcl",
    ".def",
    ".rpt",
}

COMPRESSED_TECHNOLOGY_SUFFIXES = {
    ".lib.gz",
    ".lef.gz",
    ".gds.gz",
    ".v.gz",
    ".db.gz",
    ".sp.gz",
}


class AuditError(RuntimeError):
    """Raised when an acquisition or verification requirement fails."""


def utc_now() -> str:
    return datetime.now(timezone.utc).isoformat()


def ensure_within_project(path: Path, label: str) -> Path:
    """Resolve a path and reject any location outside N200-ASAP7/."""
    resolved = path.resolve()

    try:
        resolved.relative_to(PROJECT_ROOT)
    except ValueError as exc:
        raise AuditError(
            f"Isolation violation: {label} resolves outside "
            f"N200-ASAP7/: {resolved}"
        ) from exc

    return resolved


def ensure_project_layout() -> None:
    """Validate the project root and create only approved directories."""
    if PROJECT_ROOT.name != "N200-ASAP7":
        raise AuditError(
            "Unexpected project root. Expected directory name "
            f"'N200-ASAP7', received '{PROJECT_ROOT.name}'."
        )

    for path, label in (
        (PDK_ROOT, "PDK directory"),
        (UPSTREAM_DIR, "upstream checkout"),
        (MANIFEST_PATH.parent, "manifest directory"),
        (REPORT_DIR, "report directory"),
    ):
        ensure_within_project(path, label)

    PDK_ROOT.mkdir(parents=True, exist_ok=True)
    MANIFEST_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_DIR.mkdir(parents=True, exist_ok=True)

    # Re-check after directory creation to detect unexpected symlink paths.
    for path, label in (
        (PDK_ROOT, "PDK directory"),
        (MANIFEST_PATH.parent, "manifest directory"),
        (REPORT_DIR, "report directory"),
    ):
        ensure_within_project(path, label)


def run_command(
    command: list[str],
    cwd: Path | None = None,
    check: bool = True,
) -> subprocess.CompletedProcess[str]:
    """Run a command and capture its output."""
    try:
        result = subprocess.run(
            command,
            cwd=str(cwd) if cwd else None,
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            check=False,
        )
    except FileNotFoundError as exc:
        raise AuditError(
            f"Required executable not found: {command[0]}"
        ) from exc

    if check and result.returncode != 0:
        raise AuditError(
            "Command failed:\n"
            f"Command: {' '.join(command)}\n"
            f"Exit code: {result.returncode}\n"
            f"stdout:\n{result.stdout}\n"
            f"stderr:\n{result.stderr}"
        )

    return result


def git_output(arguments: list[str], cwd: Path) -> str:
    result = run_command(
        ["git", *arguments],
        cwd=cwd,
        check=True,
    )
    return result.stdout.strip()


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()

    with path.open("rb") as file_handle:
        for chunk in iter(lambda: file_handle.read(1024 * 1024), b""):
            digest.update(chunk)

    return digest.hexdigest()


def atomic_write_text(path: Path, content: str) -> None:
    """Write a file atomically, after enforcing project isolation."""
    ensure_within_project(path, "output file")
    path.parent.mkdir(parents=True, exist_ok=True)
    ensure_within_project(path.parent, "output directory")

    temporary_path = path.with_name(path.name + ".tmp")
    ensure_within_project(temporary_path, "temporary output file")

    temporary_path.write_text(content, encoding="utf-8")
    os.replace(temporary_path, path)


def atomic_write_json(path: Path, data: dict[str, Any]) -> None:
    content = json.dumps(
        data,
        indent=2,
        sort_keys=True,
        ensure_ascii=False,
    ) + "\n"
    atomic_write_text(path, content)


def load_manifest() -> dict[str, Any]:
    """Load the existing manifest or create a structured initial manifest."""
    ensure_within_project(MANIFEST_PATH, "provenance manifest")

    if not MANIFEST_PATH.exists():
        return {
            "project": "AINeuronX N200-ASAP7",
            "manifest_version": "1.0",
            "pdk": {
                "name": "ASAP7",
                "declared_release": EXPECTED_RELEASE,
                "upstream_repository": UPSTREAM_URL,
            },
            "verification": {
                "status": "PENDING",
                "ready_for_synthesis": False,
            },
        }

    try:
        manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        raise AuditError(
            f"Unable to read valid JSON manifest: {MANIFEST_PATH}"
        ) from exc

    if not isinstance(manifest, dict):
        raise AuditError("The provenance manifest root must be a JSON object.")

    return manifest


def acquire_upstream() -> None:
    """Clone ASAP7 if absent; never reset or overwrite an existing checkout."""
    ensure_within_project(UPSTREAM_DIR, "upstream checkout")

    if not UPSTREAM_DIR.exists():
        UPSTREAM_DIR.parent.mkdir(parents=True, exist_ok=True)

        run_command(
            [
                "git",
                "clone",
                "--recurse-submodules",
                UPSTREAM_URL,
                str(UPSTREAM_DIR),
            ],
            cwd=PROJECT_ROOT,
            check=True,
        )
    else:
        if not UPSTREAM_DIR.is_dir():
            raise AuditError(
                f"Upstream path exists but is not a directory: {UPSTREAM_DIR}"
            )

        if not (UPSTREAM_DIR / ".git").exists():
            raise AuditError(
                "The upstream directory already exists but is not a Git "
                "checkout. It will not be overwritten."
            )

    ensure_within_project(UPSTREAM_DIR, "upstream checkout")

    actual_remote = git_output(
        ["remote", "get-url", "origin"],
        UPSTREAM_DIR,
    )

    normalized_actual = actual_remote.rstrip("/")
    normalized_expected = UPSTREAM_URL.rstrip("/")

    if normalized_actual.endswith(".git"):
        normalized_actual = normalized_actual[:-4]

    if normalized_expected.endswith(".git"):
        normalized_expected = normalized_expected[:-4]

    if normalized_actual.lower() != normalized_expected.lower():
        raise AuditError(
            "Unexpected upstream origin.\n"
            f"Expected: {UPSTREAM_URL}\n"
            f"Actual:   {actual_remote}"
        )


def verify_git_checkout() -> dict[str, str]:
    """Record Git identity and reject modified or conflicted upstream files."""
    branch = git_output(["branch", "--show-current"], UPSTREAM_DIR)
    commit = git_output(["rev-parse", "HEAD"], UPSTREAM_DIR)
    tree = git_output(["rev-parse", "HEAD^{tree}"], UPSTREAM_DIR)
    remote = git_output(["remote", "get-url", "origin"], UPSTREAM_DIR)

    status = git_output(
        ["status", "--porcelain", "--untracked-files=all"],
        UPSTREAM_DIR,
    )

    if status:
        raise AuditError(
            "The upstream checkout is not clean. No automatic reset or "
            "cleanup will be performed.\n"
            f"Git status:\n{status}"
        )

    return {
        "branch": branch,
        "commit": commit,
        "tree": tree,
        "remote": remote,
        "working_tree": "CLEAN",
    }


def verify_submodules() -> dict[str, Any]:
    """Initialize submodules and reject missing or conflicted submodules."""
    run_command(
        ["git", "submodule", "update", "--init", "--recursive"],
        cwd=UPSTREAM_DIR,
        check=True,
    )

    result = run_command(
        ["git", "submodule", "status", "--recursive"],
        cwd=UPSTREAM_DIR,
        check=True,
    )

    # Preserve the leading status character:
    # " " = initialized, "-" = uninitialized,
    # "+" = checkout mismatch, "U" = merge conflict.
    lines = [
        line.rstrip()
        for line in result.stdout.splitlines()
        if line.strip()
    ]

    entries: list[dict[str, str]] = []
    failures: list[str] = []

    for line in lines:
        marker = line[0]
        remainder = line[1:].strip()
        parts = remainder.split(maxsplit=1)

        commit = parts[0] if parts else ""
        path = parts[1] if len(parts) > 1 else ""

        state = {
            " ": "INITIALIZED",
            "-": "UNINITIALIZED",
            "+": "CHECKOUT_MISMATCH",
            "U": "MERGE_CONFLICT",
        }.get(marker, "UNKNOWN")

        entries.append({
            "state": state,
            "commit": commit,
            "path": path,
            "raw": line,
        })

        if state != "INITIALIZED":
            failures.append(line)

    atomic_write_text(
        SUBMODULE_STATUS_PATH,
        "\n".join(lines) + ("\n" if lines else ""),
    )

    if failures:
        raise AuditError(
            "One or more submodules are not in the expected state:\n"
            + "\n".join(failures)
        )

    return {
        "count": len(entries),
        "status": "VERIFIED",
        "entries": entries,
        "report": str(SUBMODULE_STATUS_PATH.relative_to(PROJECT_ROOT)),
    }
  

def is_technology_payload(path: Path) -> bool:
    lower_name = path.name.lower()

    if path.suffix.lower() in TECHNOLOGY_EXTENSIONS:
        return True

    return any(
        lower_name.endswith(suffix)
        for suffix in COMPRESSED_TECHNOLOGY_SUFFIXES
    )


def build_file_inventory() -> dict[str, Any]:
    """Hash all regular files in the checkout, excluding Git metadata."""
    ensure_within_project(UPSTREAM_DIR, "inventory source")

    if not UPSTREAM_DIR.is_dir():
        raise AuditError("Upstream checkout directory does not exist.")

    records: list[dict[str, Any]] = []
    technology_files: list[str] = []
    total_bytes = 0

    for path in sorted(UPSTREAM_DIR.rglob("*")):
        relative = path.relative_to(UPSTREAM_DIR)

        if ".git" in relative.parts:
            continue

        if path.is_symlink():
            target = path.resolve()

            try:
                target.relative_to(UPSTREAM_DIR)
            except ValueError as exc:
                raise AuditError(
                    f"Symlink escapes upstream checkout: {relative}"
                ) from exc

            # Symlinks are recorded, but their targets are not followed.
            records.append({
                "path": relative.as_posix(),
                "type": "symlink",
                "target": os.readlink(path),
            })
            continue

        if not path.is_file():
            continue

        digest = sha256_file(path)
        size = path.stat().st_size
        total_bytes += size

        record = {
            "path": relative.as_posix(),
            "type": "file",
            "size_bytes": size,
            "sha256": digest,
        }
        records.append(record)

        if is_technology_payload(path):
            technology_files.append(relative.as_posix())

    regular_file_count = sum(
        1 for record in records if record["type"] == "file"
    )

    if regular_file_count == 0:
        raise AuditError("The upstream checkout contains no regular files.")

    if not technology_files:
        raise AuditError(
            "No technology/library payload files were detected. "
            "The acquisition cannot be considered verified."
        )

    inventory = {
        "project": "AINeuronX N200-ASAP7",
        "inventory_version": "1.0.1",
        "generated_at_utc": utc_now(),
        "source_directory": str(UPSTREAM_DIR.relative_to(PROJECT_ROOT)),
        "hash_algorithm": "SHA-256",
        "hash_scope": (
            "Local inventory of acquired regular files. These hashes are "
            "not vendor-published checksums and are not an independent "
            "authenticity verification."
        ),
        "regular_file_count": regular_file_count,
        "symlink_count": sum(
            1 for record in records if record["type"] == "symlink"
        ),
        "total_size_bytes": total_bytes,
        "technology_payload_file_count": len(technology_files),
        "technology_payload_files": technology_files,
        "files": records,
    }

    atomic_write_json(INVENTORY_PATH, inventory)

    checksum_lines = [
        f"{record['sha256']}  {record['path']}"
        for record in records
        if record["type"] == "file"
    ]

    atomic_write_text(
        CHECKSUM_PATH,
        "\n".join(checksum_lines) + "\n",
    )

    return inventory


def update_manifest(
    manifest: dict[str, Any],
    git_info: dict[str, str],
    submodule_info: dict[str, Any],
    inventory: dict[str, Any],
) -> dict[str, Any]:
    """Update provenance information without discarding unrelated fields."""
    manifest["project"] = manifest.get(
        "project",
        "AINeuronX N200-ASAP7",
    )

    pdk = manifest.setdefault("pdk", {})
    pdk.update({
        "name": "ASAP7",
        "declared_release": EXPECTED_RELEASE,
        "upstream_repository": UPSTREAM_URL,
        "acquisition_directory": str(
            UPSTREAM_DIR.relative_to(PROJECT_ROOT)
        ),
    })

    manifest["acquisition"] = {
        "status": "ACQUIRED_AND_LOCALLY_INVENTORIED",
        "timestamp_utc": utc_now(),
        "git": git_info,
        "submodules": {
            "status": submodule_info["status"],
            "count": submodule_info["count"],
            "report": submodule_info["report"],
        },
        "inventory": {
            "status": "GENERATED",
            "file": str(INVENTORY_PATH.relative_to(PROJECT_ROOT)),
            "sha256_sums_file": str(
                CHECKSUM_PATH.relative_to(PROJECT_ROOT)
            ),
            "regular_file_count": inventory["regular_file_count"],
            "technology_payload_file_count": (
                inventory["technology_payload_file_count"]
            ),
            "total_size_bytes": inventory["total_size_bytes"],
        },
    }

    manifest["verification"] = {
        "status": "ACQUISITION_CHECKS_PASSED",
        "ready_for_synthesis": False,
        "vendor_checksum_independently_verified": False,
        "rtl_compatibility_verified": False,
        "library_compatibility_verified": False,
        "timing_constraints_verified": False,
        "physical_design_verified": False,
        "note": (
            "Successful acquisition and local inventory do not authorize "
            "synthesis or physical design."
        ),
    }

    atomic_write_json(MANIFEST_PATH, manifest)
    return manifest


def write_audit(data: dict[str, Any]) -> None:
    atomic_write_json(AUDIT_PATH, data)


def main() -> int:
    started_at = utc_now()

    audit: dict[str, Any] = {
        "project": "AINeuronX N200-ASAP7",
        "script": "pdk/asap7/acquire_and_verify.py",
        "script_version": "1.0.1",
        "started_at_utc": started_at,
        "status": "RUNNING",
        "ready_for_synthesis": False,
        "isolation": {
            "project_root": str(PROJECT_ROOT),
            "ics55_v2_modification_permitted": False,
            "all_outputs_restricted_to_n200_asap7": True,
        },
        "checks": {},
        "errors": [],
    }

    try:
        ensure_project_layout()
        audit["checks"]["project_isolation"] = "PASS"

        manifest = load_manifest()
        audit["checks"]["manifest_read"] = "PASS"

        acquire_upstream()
        audit["checks"]["upstream_acquisition"] = "PASS"

        git_info = verify_git_checkout()
        audit["git"] = git_info
        audit["checks"]["git_checkout"] = "PASS"

        submodule_info = verify_submodules()
        audit["submodules"] = submodule_info
        audit["checks"]["submodules"] = "PASS"

        inventory = build_file_inventory()
        audit["inventory"] = {
            "regular_file_count": inventory["regular_file_count"],
            "symlink_count": inventory["symlink_count"],
            "total_size_bytes": inventory["total_size_bytes"],
            "technology_payload_file_count": (
                inventory["technology_payload_file_count"]
            ),
            "inventory_file": str(
                INVENTORY_PATH.relative_to(PROJECT_ROOT)
            ),
            "sha256_sums_file": str(
                CHECKSUM_PATH.relative_to(PROJECT_ROOT)
            ),
        }
        audit["checks"]["file_inventory"] = "PASS"
        audit["checks"]["technology_payload_detection"] = "PASS"

        update_manifest(
            manifest,
            git_info,
            submodule_info,
            inventory,
        )
        audit["checks"]["manifest_update"] = "PASS"

        audit["status"] = "SUCCESS"
        audit["summary"] = (
            "ASAP7 acquisition and local provenance inventory completed. "
            "Synthesis is not authorized by this audit."
        )

    except Exception as exc:
        audit["status"] = "FAILED"
        audit["errors"].append({
            "type": type(exc).__name__,
            "message": str(exc),
        })
        audit["summary"] = (
            "ASAP7 acquisition or verification failed. "
            "Do not proceed to synthesis."
        )

    audit["finished_at_utc"] = utc_now()
    audit["ready_for_synthesis"] = False

    try:
        # The audit report is written only inside the N200-ASAP7 project.
        ensure_within_project(AUDIT_PATH, "acquisition audit report")
        REPORT_DIR.mkdir(parents=True, exist_ok=True)
        write_audit(audit)
    except Exception as report_error:
        print(
            "CRITICAL: Unable to write the acquisition audit report: "
            f"{report_error}",
            file=sys.stderr,
        )
        return 2

    print(json.dumps(audit, indent=2, ensure_ascii=False))

    if audit["status"] != "SUCCESS":
        return 1

    return 0


if __name__ == "__main__":
    sys.exit(main())
            
