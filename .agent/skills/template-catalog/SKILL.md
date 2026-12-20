---
name: template-catalog
description: Add or maintain discoverable templates and versioned catalog entries for repeatable development and administration workflows.
---

# Templates and catalogs

## Reuse and extension

Inspect established templates before introducing new defaults. Place new
families under `library/templates/<area>/<capability>/`. Preserve existing paths and
user-owned customizations. Use structured JSON/XML for structured payloads;
use Scriban only for text/source generation when justified and explicitly
approved/versioned. Rendering returns data or text; separate fragments write
files, execute CLI commands or call APIs. Do not install a renderer on import
or execute untrusted template expressions.

For a catalog-oriented family define an explicit descriptor contract:

- Stable template ID, immutable published version, schema version, description.
- Provider payload/defaults, input schema and explicit parameter bindings.
- Applicable policy/requirements, separate from the provider payload.

Discover entries from files and reject conflicting IDs/versions. Select a known
version explicitly for repeatability. Validate the descriptor and required
inputs before rendering; reject unknown parameters, invalid bindings and policy
violations. Preserve JSON types; use literal key segments or an explicit JSON
Pointer contract, not string substitutions. Reuse established JSON helpers.
Do not add a hard-coded switch for each new template type. Unit test catalog
lookup, conflicts, missing inputs, bindings, validation and rendering.

## App registration profiles (proposed)

Potential profiles: SPA, web application/BFF, web API, web API OBO,
certificate daemon, federated daemon, native client and device-code client.
Use the Graph application payload format, not legacy manifest fields. Keep
credential strategy, API permissions, app roles and owner policy explicit.
Select and validate a profile, construct a tenant-specific desired specification,
prepare a change plan, review/approve, then execute through dedicated fragments.
No automatic grants, secrets or live tenant changes during template selection.
Keep request templates (method, version, path, query, optional body) separate
from app registration payload templates. The request executor receives only a
resolved validated request and does not need to know its template identity.
