# Change review

Before handoff, verify the following or report why a check could not run:

- [ ] The requested capability belongs to the chosen domain; existing leaves and templates were inspected and reused.
- [ ] The changes are focused; no unrelated files, user edits or established contracts were replaced.
- [ ] Each leaf has a single responsibility, explicit inputs, documented output and a composable contract.
- [ ] Pipeline support was exercised with actual piped input, including empty input and multiple records; a named-parameter call alone does not prove pipeline binding.
- [ ] For a fetch-count claim, count calls at the source boundary. For example, with one search root, relocation should enumerate it zero times for a healthy solution and once for two missing members. Correct paths alone do not prove either count.
- [ ] For a compatibility claim, run the established entry point and the new composition on the same fixture; compare output shape, cardinality, and relevant error behavior.
- [ ] Naming, casing, public exports, dependency direction and version decisions follow policy.
- [ ] Discovery is read-only; mutation validates targets, supports dry-run/confirmation and preserves unrelated state.
- [ ] Logging does not contaminate pipeline output or expose secrets; native and script failures remain visible.
- [ ] Template changes are validated and deterministic; generated artifacts reference reusable implementations.
- [ ] Each changed `.ps1`/`.psm1` has a guide in the location specified by the [documentation policy](../policies/safety-and-quality.md#per-script-documentation), with Description and Samples; capability indices are current.
- [ ] The root test runner resolves `library/tests/`; architecture tests and applicable unit/composition tests discover real cases.
- [ ] Parser checks, applicable Pester unit/composition tests and `git diff --check` were run, or limitations are reported.
- [ ] Report passed, failed, and not-run checks separately. If the pinned test runner is unavailable, name the untested claim; a written test or successful parse is not a passing behavior test.
- [ ] Git patch paths match the intended root; applicability was checked against the available baseline and no patch was applied to user files without authorization.
- [ ] Remaining risks, integration-test limitations, assumptions and partial outcomes are explicit.
