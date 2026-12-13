
# ASAP7 v1.7 — Controlled PDK Acquisition

Project: AINeuronX N200-ASAP7
PDK: ASAP7 v1.7
Status: ACQUISITION PENDING
Reference: The-OpenROAD-Project/asap7

## 1. Authoritative Source

Repository:

https://github.com/The-OpenROAD-Project/asap7

Official project documentation:

https://asap.asu.edu/

## 2. Acquisition Requirements

The acquisition must preserve:

- Original upstream source.
- Complete Git commit SHA.
- All Git submodules.
- Original licensing files.
- Original directory structure.
- Original technology files.
- Original standard-cell libraries.

No upstream file may be silently modified.

## 3. Repository Acquisition

Execute from the N200-ASAP7 repository root:

```bash
mkdir -p pdk/asap7

git clone --recurse-submodules \
  https://github.com/The-OpenROAD-Project/asap7.git \
  pdk/asap7/upstream
```

## 4. Submodule Verification

Execute:

```bash
cd pdk/asap7/upstream

git submodule update --init --recursive

git submodule status --recursive

git status --short
```

All submodules must be initialized.

Any missing, modified or mismatched submodule must be investigated before acceptance.

## 5. Record Upstream Revision

Execute:

```bash
git rev-parse HEAD
git rev-parse HEAD^{tree}
git remote -v
```

Record the complete commit SHA and repository URL.

Never use an abbreviated SHA as the sole provenance identifier.

## 6. Verify Expected Components

The following directories must be present:

```text
asap7_pdk_r1p7/
asap7_sram_0p0/
asap7sc6t_26/
asap7sc7p5t_27/
asap7sc7p5t_28/
```

Verify:

- PDK core.
- SRAM resources.
- 6-track standard-cell library.
- 7.5-track version 27 library.
- 7.5-track version 28 library.

## 7. Generate SHA-256 Evidence

From the upstream repository:

```bash
mkdir -p ../../../../reports/pdk_provenance

find . -type f \
  -not -path './.git/*' \
  -print0 |
  sort -z |
  xargs -0 sha256sum \
  > ../../../../reports/pdk_provenance/ASAP7_V1_7_SHA256SUMS.txt
```

The generated checksum inventory must be retained as acquisition evidence.

## 8. Record Git Submodule Revisions

Save the output of:

```bash
git submodule status --recursive
```

in:

```text
reports/pdk_provenance/
ASAP7_V1_7_SUBMODULE_STATUS.txt
```

## 9. Licensing Review

Inspect the upstream LICENSE file and the licensing information associated with each component.

Record any separate distribution requirements.

Do not assume that separately distributed Calibre decks are included in the Git repository.

## 10. Calibre Decks

The upstream README identifies Calibre decks as a separate download.

Source:

https://asap.asu.edu/

Their acquisition, licensing and integrity must be independently documented.

Missing Calibre decks do not automatically prevent initial Yosys synthesis, but they prevent claiming completed Calibre-based physical verification.

## 11. Acceptance Criteria

The acquisition cannot be marked VERIFIED until:

- [ ] Authoritative repository confirmed.
- [ ] Full commit SHA recorded.
- [ ] All submodules initialized.
- [ ] Submodule revisions recorded.
- [ ] Required directories present.
- [ ] SHA-256 inventory generated.
- [ ] License review completed.
- [ ] Acquisition evidence archived.
- [ ] No unexpected source modifications detected.
- [ ] ICS55 V2 remains untouched.

## 12. Final Status

Initial status:

NOT VERIFIED

Permitted status transitions:

NOT VERIFIED
→ ACQUIRED
→ INTEGRITY CHECKED
→ AUDITED
→ VERIFIED

Only an approved audit can authorize the VERIFIED status.

---

AINeuronX N200-ASAP7
Controlled PDK Acquisition
