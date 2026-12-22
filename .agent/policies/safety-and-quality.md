# Safety, quality and repository changes

## Working agreement

- Read governing instructions, actual source and tests; inspect Git status and
  repository root. Do not assume a previously generated patch was applied.
- Identify reuse and the smallest coherent change. Ask before major architecture,
  dependency, version or public API decisions and ambiguous destructive work.
- Preserve unrelated user edits. Do not discard/reset/clean, commit or push
  without authorization. Do not silently install tools, change execution policy,
  alter global/user settings, or run network-dependent operations.
- Use terminating failures with contextual messages; report partial operation
  outcomes. Do not swallow errors or suppress them when logging is disabled.
- Validate before mutations, honor dry-run/confirmation contracts and separate
  live/cloud integration tests from safe local fixtures. Tenant mutations,
  credential creation, admin consent and deployment require explicit approval
  and a specified target. Never include secrets in logs, templates or patches.

## Verification

For added or modified PowerShell code, perform syntax parsing and run applicable
Pester tests using isolated temporary fixtures. Test fragment contracts and at
least one real composition. Cover missing/conflicting targets, literal paths
with spaces and wildcard-like characters, repeatability, `-WhatIf`, preservation
of unrelated properties, correct output cardinality, failure propagation and
clean success output with logging enabled and disabled. Stub/mock native tools
and external APIs when necessary. Live integration tests are opt-in and must
use an approved target and permissions. A parser check is not proof of behavior.

Run the root `Test-Library.ps1` (or `pnpm test`) where applicable after confirming its parameters and
requirements; do not install missing dependencies implicitly. Inspect the diff
and run `git diff --check`. The runner must fail on empty discovery. Maintain `library/tests/Architecture.Tests.ps1` to check per-script guides, relative references, duplicate implementation files and JSON templates. Do not disable structural assertions to hide relocation errors. State which tests/checks actually ran and which
could not run. Never claim a successful live test or apply check against a
checkout you have not inspected.

## Per-script documentation

Every `.ps1` and `.psm1` under `library/`, including tests and internal helpers,
has a `documentation/README-<ScriptBaseName>.md` relative to the script's folder.
Keep folder indexes (`README.md`) in place and guides for scripts outside
`library/` beside their scripts. Each guide has these exact headings:

```markdown
## Description

## Samples
```

Description explains responsibility, parameters, pipeline input/output,
cardinality, side effects, permissions, preconditions and significant errors.
Samples use real implemented signatures, explicit targets and safe previews for
mutation. Update the capability index alongside new or changed scripts. Avoid
duplicating implementation in documentation. Also document public module API
and dependencies in its manifest and module README.

## Git patch handoff

Create a minimal patch against the actual repository baseline when requested.
Use the correct Git root and path prefix; a library can be a subdirectory of a
larger repository. Validate the patch with `git apply --check` against the
appropriate baseline. For additive patches, a temporary clean fixture can
verify syntax and application, but is not proof of applicability to the user's
working tree. Provide installation commands that stop on failure and do not
run apply after a failed check. Never silently overwrite conflicting files.
Describe what changed, verification performed, assumptions and limitations.
