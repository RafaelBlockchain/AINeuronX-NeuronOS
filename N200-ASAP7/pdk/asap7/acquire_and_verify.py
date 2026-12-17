#!/usr/bin/env python3
"""
AINeuronX N200-ASAP7
ASAP7 PDK acquisition and provenance audit.

Version: 1.1.3

Safety policy:
- All project outputs remain inside N200-ASAP7/.
- ICS55 V2 files, configurations, RTL and workflows are out of scope.
- Existing upstream checkouts are never reset, cleaned, or overwritten.
- The upstream commit is pinned on first successful verification.
- Subsequent runs must match the pinned upstream commit.
- All five submodule commits are recorded and checked.
- Local SHA-256 values are inventory hashes, not vendor-authenticated hashes.
- Acquisition success does not authorize synthesis.
"""

from __future__ import annotations

import hashlib
import json
import os
import re
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any


SCRIPT_PATH = Path(__file__).resolve()
PROJECT_ROOT = SCRIPT_PATH.parents[2].resolve()

PDK_ROOT = (PROJECT_ROOT / "pdk" / "asap7").resolve()
UPSTREAM_DIR = (PDK_ROOT / "upstream").resolve()

MANIFEST_PATH = (
    PROJECT_ROOT
    / "pdk"
    / "manifests"
    / "ASAP7_V1_7_PROVENANCE_MANIFEST.json"
).resolve()

REPORT_DIR = (
    PROJECT_ROOT / "reports" / "pdk_provenance"
).resolve()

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

UPSTREAM_URL = (
    "https://github.com/The-OpenROAD-Project/asap7.git"
)

EXPECTED_RELEASE = "asap7_pdk_r1p7"

EXPECTED_SUBMODULES = {
    "asap7_pdk_r1p7": "58d72c9",
    "asap7_sram_0p0": "522eecc",
    "asap7sc6t_26": "390b499",
    "asap7sc7p5t_27": "adb6d0d",
    "asap7sc7p5t_28": "f970bd3",
}

TIMING_LIBRARY_SUFFIXES = (
    ".lib",
    ".lib.gz",
)

PHYSICAL_LIBRARY_SUFFIXES = (
    ".lef",
    ".lef.gz",
)

AUXILIARY_TECHNOLOGY_SUFFIXES = (
    ".gds",
    ".gds.gz",
    ".db",
    ".db.gz",
    ".sp",
    ".sp.gz",
    ".spi",
    ".cdl",
    ".sdf",
)

EXCLUDED_AS_PRIMARY_EVIDENCE = {
    ".tcl",
    ".rpt",
    ".sdc",
    ".def",
    ".tf",
    ".v",
    ".vh",
    ".sv",
}

GIT_OBJECT_ID_PATTERN = re.compile(
    r"^(?:[0-9a-f]{40}|[0-9a-f]{64})$"
)


class AuditError(RuntimeError):
    """Raised when an acquisition or verification requirement fails."""


def utc_now() -> str:
    return datetime.now(timezone.utc).isoformat()


def ensure_within_project(path: Path, label: str) -> Path:
    """Reject paths that resolve outside N200-ASAP7/."""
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
    """Validate project root and create approved directories only."""
    if PROJECT_ROOT.name != "N200-ASAP7":
        raise AuditError(
            "Unexpected project root. Expected 'N200-ASAP7', "
            f"received '{PROJECT_ROOT.name}'."
        )

    approved_paths = (
        (PDK_ROOT, "PDK directory"),
        (UPSTREAM_DIR, "upstream checkout"),
        (MANIFEST_PATH.parent, "manifest directory"),
        (REPORT_DIR, "report directory"),
    )

    for path, label in approved_paths:
        ensure_within_project(path, label)

    PDK_ROOT.mkdir(parents=True, exist_ok=True)
    MANIFEST_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_DIR.mkdir(parents=True, exist_ok=True)

    for path, label in approved_paths:
        if path.exists():
            ensure_within_project(path, label)


def run_command(
    command: list[str],
    cwd: Path | None = None,
    check: bool = True,
) -> subprocess.CompletedProcess[str]:
    """Run a command and capture stdout/stderr."""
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
        for chunk in iter(
            lambda: file_handle.read(1024 * 1024),
            b"",
        ):
            digest.update(chunk)

    return digest.hexdigest()


def atomic_write_text(path: Path, content: str) -> None:
    """Write atomically, enforcing project isolation."""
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
    """Load the existing provenance manifest."""
    ensure_within_project(MANIFEST_PATH, "provenance manifest")

    if not MANIFEST_PATH.is_file():
        raise AuditError(
            "The expected provenance manifest does not exist: "
            f"{MANIFEST_PATH}"
        )

    try:
        manifest = json.loads(
            MANIFEST_PATH.read_text(encoding="utf-8")
        )
    except (OSError, json.JSONDecodeError) as exc:
        raise AuditError(
            "Unable to read a valid provenance manifest."
        ) from exc

    if not isinstance(manifest, dict):
        raise AuditError(
            "The provenance manifest root must be a JSON object."
        )

    return manifest


def acquire_upstream() -> None:
    """
    Clone upstream if absent.
    Never reset, clean, or overwrite an existing checkout.
    """
    ensure_within_project(UPSTREAM_DIR, "upstream checkout")

    if not UPSTREAM_DIR.exists():
        UPSTREAM_DIR.parent.mkdir(
            parents=True,
            exist_ok=True,
        )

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
                "Upstream path exists but is not a directory."
            )

        git_directory = UPSTREAM_DIR / ".git"

        if not git_directory.exists():
            raise AuditError(
                "Upstream directory exists but is not a Git "
                "checkout. It will not be overwritten."
            )

    ensure_within_project(UPSTREAM_DIR, "upstream checkout")

    actual_remote = git_output(
        ["remote", "get-url", "origin"],
        UPSTREAM_DIR,
    )

    def normalize_remote(value: str) -> str:
        normalized = value.strip().rstrip("/")

        if normalized.endswith(".git"):
            normalized = normalized[:-4]

        return normalized.lower()

    if normalize_remote(actual_remote) != normalize_remote(
        UPSTREAM_URL
    ):
        raise AuditError(
            "Unexpected upstream origin.\n"
            f"Expected: {UPSTREAM_URL}\n"
            f"Actual:   {actual_remote}"
        )


def verify_git_checkout(
    manifest: dict[str, Any],
) -> dict[str, Any]:
    """
    Verify clean checkout and pin the full upstream commit.

    The first successful run records the current commit.
    Later runs reject any different commit.
    """
    branch = git_output(
        ["branch", "--show-current"],
        UPSTREAM_DIR,
    )

    commit = git_output(
        ["rev-parse", "HEAD"],
        UPSTREAM_DIR,
    )

    tree = git_output(
        ["rev-parse", "HEAD^{tree}"],
        UPSTREAM_DIR,
    )

    remote = git_output(
        ["remote", "get-url", "origin"],
        UPSTREAM_DIR,
    )

    if not GIT_OBJECT_ID_PATTERN.fullmatch(commit):
        raise AuditError(
            f"Invalid full upstream commit SHA: {commit}"
        )

    status = git_output(
        ["status", "--porcelain", "--untracked-files=all"],
        UPSTREAM_DIR,
    )

    if status:
        raise AuditError(
            "Upstream checkout is not clean. No automatic reset "
            "or cleanup will be performed.\n"
            f"Git status:\n{status}"
        )

    pdk = manifest.setdefault("pdk", {})
    if not isinstance(pdk, dict):
        raise AuditError("Manifest field 'pdk' must be an object.")

    pinned_commit = pdk.get("upstream_commit")

    if pinned_commit:
        if pinned_commit != commit:
            raise AuditError(
                "Upstream commit differs from the pinned manifest.\n"
                f"Pinned:  {pinned_commit}\n"
                f"Current: {commit}\n"
                "No automatic checkout change is permitted."
            )

        pin_status = "VERIFIED_EXISTING_PIN"
    else:
        pdk["upstream_commit"] = commit
        pdk["upstream_commit_status"] = (
            "PINNED_ON_FIRST_VERIFIED_ACQUISITION"
        )
        pin_status = "PINNED_ON_THIS_RUN"

    return {
        "branch": branch,
        "commit": commit,
        "tree": tree,
        "remote": remote,
        "working_tree": "CLEAN",
        "pin_status": pin_status,
    }


def verify_submodules() -> dict[str, Any]:
    """Initialize and verify all expected recursive submodules."""
    run_command(
        [
            "git",
            "submodule",
            "update",
            "--init",
            "--recursive",
        ],
        cwd=UPSTREAM_DIR,
        check=True,
    )

    result = run_command(
        [
            "git",
            "submodule",
            "status",
            "--recursive",
        ],
        cwd=UPSTREAM_DIR,
        check=True,
    )

    lines = [
        line.rstrip()
        for line in result.stdout.splitlines()
        if line.strip()
    ]

    entries: list[dict[str, str]] = []
    failures: list[str] = []
    seen_paths: set[str] = set()

    for line in lines:
        status_match = re.fullmatch(
            r"([ +-U])([0-9a-f]{40}|[0-9a-f]{64})\s+(\S+)"
            r"(?:\s+\([^)]*\))?",
            line,
        )

        if status_match is None:
            entries.append({
                "path": "",
                "commit": "",
                "state": "INVALID_STATUS_ENTRY",
                "expected_commit_prefix": "",
                "raw": line,
            })
            failures.append(
                f"INVALID_STATUS_ENTRY: {line}"
            )
            continue

        marker, commit, path = status_match.groups()

        state = {
            " ": "INITIALIZED",
            "-": "UNINITIALIZED",
            "+": "CHECKOUT_MISMATCH",
            "U": "MERGE_CONFLICT",
        }[marker]

        expected_prefix = EXPECTED_SUBMODULES.get(path)

        if path in seen_paths:
            state = "DUPLICATE_SUBMODULE_ENTRY"

        seen_paths.add(path)

        if expected_prefix is None:
            state = "UNEXPECTED_SUBMODULE"

        elif not commit.startswith(expected_prefix):
            state = "EXPECTED_COMMIT_MISMATCH"

        entry = {
            "path": path,
            "commit": commit,
            "state": state,
            "expected_commit_prefix": expected_prefix or "",
            "raw": line,
        }

        entries.append(entry)

        if state != "INITIALIZED":
            failures.append(
                f"{path}: {state}; commit={commit}"
            )

    missing = sorted(
        set(EXPECTED_SUBMODULES) - seen_paths
    )

    if missing:
        failures.extend(
            f"{path}: MISSING_SUBMODULE"
            for path in missing
        )

    atomic_write_text(
        SUBMODULE_STATUS_PATH,
        "\n".join(lines) + ("\n" if lines else ""),
    )

    if failures:
        raise AuditError(
            "Submodule verification failed:\n"
            + "\n".join(failures)
        )

    return {
        "status": "VERIFIED",
        "count": len(entries),
        "entries": entries,
        "report": str(
            SUBMODULE_STATUS_PATH.relative_to(PROJECT_ROOT)
        ),
    }


def is_suffix_match(
    filename: str,
    suffixes: tuple[str, ...],
) -> bool:
    lower_name = filename.lower()
    return any(
        lower_name.endswith(suffix)
        for suffix in suffixes
    )


def classify_technology_payload(path: Path) -> str | None:
    """
    Classify actual technology payload.

    Auxiliary scripts, reports, constraints, definitions and RTL
    are not accepted as primary library evidence.
    """
    filename = path.name.lower()

    if is_suffix_match(
        filename,
        TIMING_LIBRARY_SUFFIXES,
    ):
        return "TIMING_LIBRARY"

    if is_suffix_match(
        filename,
        PHYSICAL_LIBRARY_SUFFIXES,
    ):
        return "PHYSICAL_LIBRARY"

    if is_suffix_match(
        filename,
        AUXILIARY_TECHNOLOGY_SUFFIXES,
    ):
        return "AUXILIARY_TECHNOLOGY"

    if path.suffix.lower() in EXCLUDED_AS_PRIMARY_EVIDENCE:
        return "EXCLUDED_AUXILIARY"

    return None


def is_license_file(path: Path) -> bool:
    """Identify license and notice files without claiming review."""
    name = path.name.lower()

    exact_names = {
        "license",
        "license.txt",
        "license.md",
        "copying",
        "copying.txt",
        "notice",
        "notice.txt",
        "third_party_licenses",
        "third_party_licenses.txt",
    }

    if name in exact_names:
        return True

    return (
        name.startswith("license.")
        or name.startswith("copying.")
        or name.startswith("notice.")
    )
                           

def build_file_inventory() -> dict[str, Any]:
    """
    Hash regular files and classify technology payload.

    Synthesis-readiness requires both timing-library and
    physical-library evidence. This check does not establish
    library correctness or tool compatibility.

        """
    ensure_within_project(
        UPSTREAM_DIR,
        "inventory source",
    )

    if not UPSTREAM_DIR.is_dir():
        raise AuditError(
            "Upstream checkout directory does not exist."
        )

    release_dir = UPSTREAM_DIR / EXPECTED_RELEASE

    if not release_dir.is_dir():
        raise AuditError(
            "Expected ASAP7 release directory is missing: "
            f"{EXPECTED_RELEASE}"
        )

    records: list[dict[str, Any]] = []
    timing_files: list[str] = []
    physical_files: list[str] = []
    auxiliary_files: list[str] = []
    license_files: list[str] = []

    total_bytes = 0
    symlink_count = 0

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
                    "Symlink escapes upstream checkout: "
                    f"{relative}"
                ) from exc

            records.append({
                "path": relative.as_posix(),
                "type": "symlink",
                "target": os.readlink(path),
            })

            symlink_count += 1
            continue

        if not path.is_file():
            continue

        ensure_within_project(
            path,
            "inventory file",
        )

        digest = sha256_file(path)
        size = path.stat().st_size
        total_bytes += size

        record: dict[str, Any] = {
            "path": relative.as_posix(),
            "type": "file",
            "size_bytes": size,
            "sha256": digest,
        }

        classification = classify_technology_payload(path)

        if classification:
            record["technology_class"] = classification

        if classification == "TIMING_LIBRARY":
            timing_files.append(relative.as_posix())

        elif classification == "PHYSICAL_LIBRARY":
            physical_files.append(relative.as_posix())

        elif classification == "AUXILIARY_TECHNOLOGY":
            auxiliary_files.append(relative.as_posix())

        if is_license_file(path):
            license_files.append(relative.as_posix())
            record["license_candidate"] = True

        records.append(record)

    regular_file_count = sum(
        1
        for record in records
        if record["type"] == "file"
    )

    if regular_file_count == 0:
        raise AuditError(
            "The upstream checkout contains no regular files."
        )

    if not timing_files:
        raise AuditError(
            "No timing-library payload was detected. "
            "At least one .lib or .lib.gz file is required."
        )

    if not physical_files:
        raise AuditError(
            "No physical-library payload was detected. "
            "At least one .lef or .lef.gz file is required."
        )

    inventory = {
        "project": "AINeuronX N200-ASAP7",
        "inventory_version": "1.1.0",
        "generated_at_utc": utc_now(),
        "source_directory": str(
            UPSTREAM_DIR.relative_to(PROJECT_ROOT)
        ),
        "release_directory": EXPECTED_RELEASE,
        "hash_algorithm": "SHA-256",
        "hash_scope": (
            "Local inventory of acquired regular files. "
            "These hashes are not vendor-published checksums "
            "and do not independently authenticate the source."
        ),
        "regular_file_count": regular_file_count,
        "symlink_count": symlink_count,
        "total_size_bytes": total_bytes,
        "technology_payload": {
            "timing_library_count": len(timing_files),
            "timing_library_files": timing_files,
            "physical_library_count": len(physical_files),
            "physical_library_files": physical_files,
            "auxiliary_technology_count": len(auxiliary_files),
            "auxiliary_technology_files": auxiliary_files,
        },
        "license_inventory": {
            "candidate_count": len(license_files),
            "candidate_files": license_files,
            "review_status": "NOT_REVIEWED",
        },
        "files": records,
    }

    atomic_write_json(
        INVENTORY_PATH,
        inventory,
    )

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
    git_info: dict[str, Any],
    submodule_info: dict[str, Any],
    inventory: dict[str, Any],
) -> dict[str, Any]:
    """
    Update provenance fields while preserving unrelated manifest data.

    No license, vendor checksum, Calibre, RTL or synthesis
    verification is claimed by this acquisition audit.
    """
    manifest["project"] = "AINeuronX N200-ASAP7"
    manifest["manifest_version"] = "1.1.1"
    manifest["status"] = "ACQUISITION_AUDITED"

    pdk = manifest.setdefault("pdk", {})

    if not isinstance(pdk, dict):
        raise AuditError(
            "Manifest field 'pdk' must be an object."
        )

    pdk.update({
        "name": "ASAP7",
        "version": "1.7",
        "release_identifier": "r1p7",
        "declared_release": EXPECTED_RELEASE,
        "primary_upstream_repository": UPSTREAM_URL,
        "upstream_commit": git_info["commit"],
        "upstream_commit_status": "PINNED_AND_VERIFIED",
        "acquisition_directory": str(
            UPSTREAM_DIR.relative_to(PROJECT_ROOT)
        ),
    })

    provenance = manifest.setdefault(
        "provenance",
        {},
    )

    if not isinstance(provenance, dict):
        raise AuditError(
            "Manifest field 'provenance' must be an object."
        )

    source_verification = provenance.setdefault(
        "source_verification",
        {},
    )

    if not isinstance(source_verification, dict):
        raise AuditError(
            "Manifest field 'provenance.source_verification' "
            "must be an object."
        )

    source_verification.update({
        "upstream_identity_confirmed": True,
        "version_1_7_documented": True,
        "commit_pinned": True,
    })

    components = manifest.setdefault(
        "repository_components",
        {},
    )

    if not isinstance(components, dict):
        raise AuditError(
            "Manifest field 'repository_components' "
            "must be an object."
        )

    component_records = {
        entry["path"]: entry["commit"]
        for entry in submodule_info["entries"]
    }

    pdk_core = components.setdefault(
        "pdk_core",
        {},
    )

    pdk_core.update({
        "directory": "asap7_pdk_r1p7",
        "full_commit_sha": component_records[
            "asap7_pdk_r1p7"
        ],
        "verification_status": "COMMIT_VERIFIED",
    })

    sram = components.setdefault(
        "sram",
        {},
    )

    sram.update({
        "directory": "asap7_sram_0p0",
        "full_commit_sha": component_records[
            "asap7_sram_0p0"
        ],
        "verification_status": "COMMIT_VERIFIED",
    })

    library_records = {
        "asap7sc6t_26": {
            "library_type": "6-track",
            "library_version": "26",
        },
        "asap7sc7p5t_27": {
            "library_type": "7.5-track",
            "library_version": "27",
        },
        "asap7sc7p5t_28": {
            "library_type": "7.5-track",
            "library_version": "28",
        },
    }

    components["standard_cell_libraries"] = [
        {
            "directory": name,
            **metadata,
            "full_commit_sha": component_records[name],
            "verification_status": "COMMIT_VERIFIED",
        }
        for name, metadata in library_records.items()
    ]

    acquisition = {
        "status": "ACQUIRED_AND_LOCALLY_INVENTORIED",
        "timestamp_utc": utc_now(),
        "retrieval_method": "GIT_CLONE_RECURSIVE_OR_EXISTING_CHECKOUT",
        "git": git_info,
        "submodules": {
            "status": submodule_info["status"],
            "count": submodule_info["count"],
            "entries": submodule_info["entries"],
            "report": submodule_info["report"],
        },
        "inventory": {
            "status": "GENERATED",
            "file": str(
                INVENTORY_PATH.relative_to(PROJECT_ROOT)
            ),
            "sha256_sums_file": str(
                CHECKSUM_PATH.relative_to(PROJECT_ROOT)
            ),
            "regular_file_count": inventory[
                "regular_file_count"
            ],
            "symlink_count": inventory["symlink_count"],
            "total_size_bytes": inventory[
                "total_size_bytes"
            ],
            "timing_library_count": inventory[
                "technology_payload"
            ]["timing_library_count"],
            "physical_library_count": inventory[
                "technology_payload"
            ]["physical_library_count"],
        },
        "license_inventory": inventory["license_inventory"],
    }

    manifest["acquisition_record"] = {
        "acquisition_date_utc": utc_now(),
        "retrieval_method": acquisition["retrieval_method"],
        "repository_commit_full_sha": git_info["commit"],
        "archive_filename": None,
        "archive_sha256": None,
        "archive_size_bytes": None,
        "submodules_initialized": True,
        "submodule_status_recorded": True,
        "file_inventory_generated": True,
        "individual_checksums_generated": True,
        "license_files_reviewed": False,
        "license_files_identified": (
            inventory["license_inventory"]["candidate_count"]
        ),
    }

    manifest["acquisition"] = acquisition

    manifest["integrity_results"] = {
        "source_identity": "UPSTREAM_REMOTE_VERIFIED",
        "version_identity": "RELEASE_DIRECTORY_VERIFIED",
        "repository_commit": "PINNED_AND_VERIFIED",
        "archive_integrity": "NOT_APPLICABLE_GIT_ACQUISITION",
        "individual_file_integrity": (
            "LOCAL_SHA256_INVENTORY_GENERATED"
        ),
        "submodule_integrity": "EXPECTED_COMMITS_VERIFIED",
        "license_compliance": "PENDING_MANUAL_REVIEW",
        "calibre_deck_integrity": "NOT_ACQUIRED",
        "vendor_checksum_authentication": "NOT_VERIFIED",
        "overall_status": "ACQUISITION_AUDIT_PASSED",
    }

    manifest["license"]["license_verification"] = (
        "PENDING_LOCAL_REVIEW"
    )
    manifest["license"]["third_party_components"] = (
        "MUST_BE_REVIEWED_INDIVIDUALLY"
    )

    manifest["calibre_decks"]["status"] = "NOT_ACQUIRED"
    manifest["calibre_decks"]["sha256_verified"] = False

    manifest["acceptance_criteria"] = {
        "source_provenance_confirmed": True,
        "version_confirmed": True,
        "commit_pinned": True,
        "all_submodules_present": True,
        "licenses_reviewed": False,
        "license_files_identified": (
            inventory["license_inventory"]["candidate_count"] > 0
        ),
        "file_inventory_complete": True,
        "all_checksums_generated": True,
        "vendor_checksums_independently_verified": False,
        "integrity_audit_passed": True,
        "calibre_decks_acquired": False,
        "rtl_compatibility_verified": False,
        "library_compatibility_verified": False,
        "timing_constraints_verified": False,
        "physical_design_verified": False,
        "ics55_v2_untouched": True,
        "ready_for_synthesis": False,
    }

    manifest["verification"] = {
        "status": "ACQUISITION_CHECKS_PASSED",
        "ready_for_synthesis": False,
        "vendor_checksum_independently_verified": False,
        "license_compliance_verified": False,
        "calibre_decks_acquired": False,
        "rtl_compatibility_verified": False,
        "library_compatibility_verified": False,
        "timing_constraints_verified": False,
        "physical_design_verified": False,
        "note": (
            "This audit verifies acquisition, commit provenance, "
            "submodule commits and local file inventory only. "
            "It does not authorize synthesis or physical design."
        ),
    }

    atomic_write_json(
        MANIFEST_PATH,
        manifest,
    )

    return manifest


def write_audit(data: dict[str, Any]) -> None:
    atomic_write_json(
        AUDIT_PATH,
        data,
    )


def main() -> int:
    started_at = utc_now()

    audit: dict[str, Any] = {
        "project": "AINeuronX N200-ASAP7",
        "script": "pdk/asap7/acquire_and_verify.py",
        "script_version": "1.1.3",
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

        git_info = verify_git_checkout(manifest)
        audit["git"] = git_info
        audit["checks"]["git_checkout_and_commit_pin"] = "PASS"

        submodule_info = verify_submodules()
        audit["submodules"] = submodule_info
        audit["checks"]["submodule_commit_verification"] = "PASS"

        inventory = build_file_inventory()

        audit["inventory"] = {
            "regular_file_count": inventory[
                "regular_file_count"
            ],
            "symlink_count": inventory["symlink_count"],
            "total_size_bytes": inventory["total_size_bytes"],
            "timing_library_count": inventory[
                "technology_payload"
            ]["timing_library_count"],
            "physical_library_count": inventory[
                "technology_payload"
            ]["physical_library_count"],
            "auxiliary_technology_count": inventory[
                "technology_payload"
            ]["auxiliary_technology_count"],
            "license_candidate_count": inventory[
                "license_inventory"
            ]["candidate_count"],
            "inventory_file": str(
                INVENTORY_PATH.relative_to(PROJECT_ROOT)
            ),
            "sha256_sums_file": str(
                CHECKSUM_PATH.relative_to(PROJECT_ROOT)
            ),
        }

        audit["checks"]["file_inventory"] = "PASS"
        audit["checks"]["timing_library_detection"] = "PASS"
        audit["checks"]["physical_library_detection"] = "PASS"
        audit["checks"]["license_file_inventory"] = (
            "PASS" if inventory["license_inventory"][
                "candidate_count"
            ] > 0 else "REVIEW_REQUIRED"
        )

        update_manifest(
            manifest,
            git_info,
            submodule_info,
            inventory,
        )

        audit["checks"]["manifest_update"] = "PASS"

        audit["status"] = "SUCCESS"
        audit["summary"] = (
            "ASAP7 acquisition, commit pinning, submodule "
            "verification and local inventory completed. "
            "License review, vendor checksum authentication, "
            "Calibre acquisition and synthesis qualification "
            "remain pending."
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
        ensure_within_project(
            AUDIT_PATH,
            "acquisition audit report",
        )

        REPORT_DIR.mkdir(
            parents=True,
            exist_ok=True,
        )

        write_audit(audit)

    except Exception as report_error:
        print(
            "CRITICAL: Unable to write acquisition audit: "
            f"{report_error}",
            file=sys.stderr,
        )
        return 2

    print(
        json.dumps(
            audit,
            indent=2,
            ensure_ascii=False,
        )
    )

    if audit["status"] != "SUCCESS":
        return 1

    return 0


if __name__ == "__main__":
    sys.exit(main())
