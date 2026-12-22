---
name: add-feature-area
description: Extend the maintenance PowerShell library with a new independently meaningful capability or a new domain, while preserving composability and existing contracts.
---

# Add a capability or feature area

Read `AGENTS.md` and its policies first. Read the architecture charter when
present. A feature area is a reusable resource/capability family, not a
project-specific workflow or a new location for a generic helper.

1. **Locate ownership.** Inspect the actual tree, feature documentation,
   tests, templates and existing APIs. Identify current owners and reuse
   candidates. Add a subfolder to the existing owner when possible. Explain
   why a new first-level domain is necessary before introducing it.
2. **Define a narrow slice.** Identify the resource, initial creation versus
   maintenance, separate discovery/mutation/relationship operations, accepted
   input, output, cardinality, dependencies and side effects. Ask before major
   scope, version, architecture or public contract decisions. Do not generate
   a speculative CRUD matrix or all future capabilities.
3. **Propose structure.** Use meaningful subfolders and independent leaf script
   files. For an approved module, include a thin loader and explicit manifest;
   retain existing standalone entry points. Only create files that serve the
   current request.

   ```text
   library/
     <area>/
       README.md
       <Capability>/
         Get-<Resource>.ps1
         documentation/README-Get-<Resource>.md
         New-<Resource>.ps1        # only when needed
         documentation/README-New-<Resource>.md
     templates/<area>/             # only when templates are needed
     tests/<area>/<Capability>/<Area>.Tests.ps1
     tests/<area>/<Capability>/documentation/README-<Area>.Tests.md
   ```

4. **Implement leaves before workflows.** Reuse generic filesystem/JSON,
   process and provider capabilities. Keep the public contract small and domain
   identifiers explicit. Add shared helpers only for actual reuse. Prefer
   native commands and official SDKs. Respect `-WhatIf`, safety and logging.
5. **Prove one composition.** Define a compatible pipeline or explicit adapter
   using the new operation. Keep project-specific orchestration outside the
   generic library. If driven by templates, follow the template-catalog skill.
6. **Verify and deliver.** Add tests for the leaf and composition, feature
   documentation and domain/root indexes. Follow the verification policy and
   checklist. Deliver a minimal patch when requested.

## Example: Entra app registrations (proposed)

Start with local catalog discovery and read-only app registration discovery.
Expose only major Entra operations under `library/azure/entra-id/`. Keep example
checks under `library/tests/`, not alongside user-facing operations. Keep only small
reusable Entra functions under `library/internal/Fragments/Azure/entra-id/`
and reusable Graph API operations under `library/internal/Fragments/Azure/graphApi/`.
Keep Entra Bicep templates under `library/templates/bicep/azure-entra-id/`.
Reuse JSON/file helpers and official Graph functionality; add shared Graph
transport only when actual reusable infrastructure is needed. Later increments
can add specification validation, plan generation, creation, update, ownership,
permissions and credentials. Keep tenant changes and consent separately
approved. This is a feature-slice example, not authorization to deploy it.
