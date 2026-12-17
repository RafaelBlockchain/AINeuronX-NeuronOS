
# ASAP7 v1.7 — Controlled PDK Acquisition

Project: AINeuronX N200-ASAP7  
PDK: ASAP7 v1.7  
Upstream: The-OpenROAD-Project/asap7  
Acquisition status: ACQUISITION_AUDITED  
Synthesis qualification: NOT APPROVED  
Acquisition script: `pdk/asap7/acquire_and_verify.py`  
Script version: 1.1.3

## 1. Purpose

This directory documents the controlled acquisition and provenance verification process for the ASAP7 v1.7 predictive research PDK.

The acquisition process preserves the upstream repository identity, pinned Git commit, initialized submodules, original directory structure and local file inventory.

Acquisition success does not constitute foundry qualification, manufacturing readiness, RTL compatibility, timing closure, physical-design verification or authorization for synthesis.

## 2. Authoritative Upstream Source

Repository:

https://github.com/The-OpenROAD-Project/asap7

Official project documentation:

https://asap.asu.edu/

Upstream repository URL:

`https://github.com/The-OpenROAD-Project/asap7.git`

The acquisition script verifies the upstream repository and records the complete commit SHA.

The upstream commit used in the verified acquisition is:

`d24f8b857ff74cf5b21ab18a7e1b11a3954c449b`

The pinned commit must remain consistent across subsequent verification runs.

## 3. Acquisition Directory Structure

The acquired upstream repository is stored at:

```text
N200-ASAP7/
└── pdk/
    └── asap7/
        ├── README.md
        ├── acquire_and_verify.py
        └── upstream/
```

The upstream checkout must retain its original repository structure.

The acquisition process must not silently modify upstream files.

## 4. Automated Acquisition and Verification

Run the approved acquisition script from the repository root:

```bash
python3 N200-ASAP7/pdk/asap7/acquire_and_verify.py
```

The script performs the following operations:

- Validates project isolation.
- Reads the provenance manifest.
- Acquires or verifies the upstream repository.
- Verifies the pinned upstream commit.
- Initializes and verifies all required Git submodules.
- Generates a complete local file inventory.
- Generates individual local SHA-256 checksums.
- Detects timing and physical-design library resources.
- Inventories potential license and notice files.
- Updates the provenance manifest.
- Generates a machine-readable acquisition audit.

Existing upstream checkouts are not reset, cleaned or overwritten.

All generated project outputs are restricted to `N200-ASAP7/`.

## 5. Required Upstream Components

The following directories must be present:

```text
asap7_pdk_r1p7/
asap7_sram_0p0/
asap7sc6t_26/
asap7sc7p5t_27/
asap7sc7p5t_28/
```

They represent:

- ASAP7 core PDK resources.
- SRAM resources.
- 6-track standard-cell library.
- 7.5-track version 27 standard-cell library.
- 7.5-track version 28 standard-cell library.

All five submodules must be initialized and checked against their expected commits.

## 6. Provenance and Submodule Verification

The upstream repository identity is established through:

```bash
git -C N200-ASAP7/pdk/asap7/upstream rev-parse HEAD
git -C N200-ASAP7/pdk/asap7/upstream rev-parse HEAD^{tree}
git -C N200-ASAP7/pdk/asap7/upstream remote -v
git -C N200-ASAP7/pdk/asap7/upstream submodule status --recursive
```

The full commit SHA and submodule revisions must be retained as provenance evidence.

Abbreviated commit identifiers may be used for display but never as the sole provenance identifier.

Any missing, modified or mismatched submodule must be investigated before accepting the acquisition.

## 7. Acquisition Evidence

All generated evidence must remain inside:

```text
N200-ASAP7/reports/pdk_provenance/
```

Expected evidence files:

```text
ASAP7_V1_7_ACQUISITION_AUDIT.json
ASAP7_V1_7_FILE_INVENTORY.json
ASAP7_V1_7_SHA256SUMS.txt
ASAP7_V1_7_SUBMODULE_STATUS.txt
```

The evidence includes:

- Acquisition audit results.
- Complete local file inventory.
- Individual local SHA-256 values.
- Git submodule status and commit verification.
- Detected technology-library resources.
- License-file candidate inventory.

The approved acquisition script manages these output paths. Do not generate duplicate evidence in alternative directories.

## 8. SHA-256 Integrity Scope

The generated SHA-256 inventory records local file hashes.

These hashes establish a reproducible local inventory but do not independently authenticate the files against vendor-published checksums.

The following statuses must remain distinct:

- Local SHA-256 inventory generated.
- Vendor checksum independently authenticated.
- Archive integrity verified, when applicable.
- Upstream Git commit pinned and verified.

A successful local checksum generation must never be described as vendor checksum authentication.

## 9. Licensing Review

The acquisition process identifies potential license and notice files.

Identification does not constitute legal review.

Before redistribution or commercial use, review:

- The upstream license.
- Licensing terms for each submodule.
- Standard-cell library distribution requirements.
- SRAM resource licensing.
- Any additional component-specific notices.

Record applicable restrictions and distribution obligations.

The acquisition audit must not mark licensing compliance verified until the required manual review is complete.

## 10. Calibre Decks

Calibre technology files and verification decks may require separate acquisition and licensing.

Official project source:

https://asap.asu.edu/

Their acquisition, licensing, provenance and integrity must be independently documented.

Missing Calibre decks do not automatically prevent initial Yosys synthesis experiments.

However, their absence prevents any claim of completed Calibre-based physical verification.

## 11. Current Acquisition Status

The acquisition audit completed successfully.

Verified acquisition properties:

- Upstream repository identity confirmed.
- ASAP7 v1.7 source identified.
- Upstream commit pinned.
- Five submodules initialized and verified.
- Local file inventory generated.
- Local SHA-256 inventory generated.
- Timing and physical library resources inventoried.
- Potential license files identified.
- Provenance manifest updated.

Remaining qualification activities:

- Manual license review.
- Independent vendor checksum authentication.
- Calibre deck acquisition and verification.
- N200 RTL compatibility verification.
- Standard-cell library compatibility verification.
- Timing constraints and timing analysis.
- Physical-design qualification.

Current synthesis readiness:

`NOT READY FOR SYNTHESIS`

## 12. Acceptance Criteria

Acquisition audit acceptance requires:

- [x] Authoritative upstream repository confirmed.
- [x] Full upstream commit SHA pinned.
- [x] All required submodules initialized.
- [x] Submodule revisions verified.
- [x] Required upstream directories present.
- [x] Local file inventory generated.
- [x] Local SHA-256 inventory generated.
- [x] Acquisition audit completed successfully.
- [x] Provenance manifest updated.
- [ ] License review completed.
- [ ] Vendor checksums independently authenticated.
- [ ] Calibre decks acquired and verified.
- [ ] N200 RTL compatibility verified.
- [ ] Standard-cell library compatibility verified.
- [ ] Timing constraints verified.
- [ ] Physical-design verification completed.

The acquisition audit and synthesis qualification are separate acceptance stages.

## 13. Project Isolation

The acquisition script must preserve the following boundaries:

- All acquisition outputs remain inside `N200-ASAP7/`.
- Existing upstream content is not silently modified.
- The pinned upstream commit is preserved.
- Submodule revisions are checked on every verification run.
- N200 ICS55 V2 RTL, configurations and workflows remain untouched.
- Acquisition success never automatically authorizes synthesis.

## 14. Status Definitions

| Status | Meaning |
|---|---|
| NOT VERIFIED | Acquisition evidence is insufficient. |
| ACQUIRED | Upstream source has been acquired. |
| INTEGRITY CHECKED | Repository and local inventory checks completed. |
| ACQUISITION_AUDITED | Acquisition audit passed. |
| VERIFIED | All formally required verification criteria approved. |

`ACQUISITION_AUDITED` does not imply `VERIFIED`.

`VERIFIED` does not automatically imply synthesis readiness.

Synthesis readiness requires its own explicit technical qualification and approval.

---

AINeuronX N200-ASAP7  
Controlled PDK Acquisition  
ASAP7 v1.7
