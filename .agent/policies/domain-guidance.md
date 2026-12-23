# Domain guidance

## Filesystem and JSON

### Filesystem I/O boundary

Within `library/internal/Fragments/`, only `FileSystem/` owns direct file and
directory access: existence and metadata checks, enumeration, opening streams,
reading, writing, copying, moving and deletion. This includes private helpers.
For example, a .NET project reader must not construct `[IO.StreamReader]`
from a path or substitute `Get-Content` for it. It calls a filesystem fragment
to read the text, then interprets the returned data. Pure in-memory parsing
and path-string manipulation do not themselves access the filesystem.

Check existing filesystem fragments first. If none fits, add a focused one
there rather than hiding I/O in a domain wrapper. Preserve the caller's actual
contract: for an encoding-preserving edit, test that the reader reports the
detected encoding and the writer preserves the original byte-order mark or its
absence. A text-only result is not an interchangeable substitute.

Keep path discovery, lookup, existence, creation, copying, insertion, deletion
and traversal separate. Reuse `Get-Folder.ps1` for directory discovery where
appropriate. Do not follow directory links implicitly. Recursive deletion and
overwrite require deliberate options. Preserve existing files by default.

Strict JSON is not JSONC. Edit JSON through structured CRUD, not regex or string
replacement. Existing nested-key contracts use arrays of literal property names;
npm scopes and dots are not path separators. Distinguish null from absent keys;
use presence checks. Preserve unrelated keys, case, objects and arrays. Validate
before writing; use a same-directory temporary file to avoid partial writes and
document single-writer limitations and formatting normalization.

## npm and TypeScript

Keep package name, `dependencies`, `devDependencies` and `scripts` operations
separate and reuse JSON fragments. Do not implicitly install dependencies,
rewrite lockfiles or publish packages. Preserve custom manifests and source.

The default creation layout is a private workspace containing root `package.json`
and `base.tsconfig.json`, `application/`, and `packages/<module>/`; programs and
modules contain `src/`, `test/`, `package.json`, and `tsconfig.json`. Use existing
templates, including these baseline mappings where present:

| Template | Target |
| --- | --- |
| `library/templates/workspace/package.json` | root package.json |
| `library/templates/program/base.tsconfig.json` | root base.tsconfig.json |
| `library/templates/program/package.json` | application/package.json |
| `library/templates/program/tsconfig.json` | application/tsconfig.json |
| `library/templates/modules/package.json` | packages/module/package.json |
| `library/templates/modules/tsconfig.json` | packages/module/tsconfig.json |

Set the desired package name before writing a new manifest, preserve existing
manifests on reinitialization and use relative references to the shared base
configuration. An explicit install fragment reconciles dependency changes. Select the exact npm template profile version via the catalog; keep exports and TypeScript output paths consistent.
Rules such as `*-module` depending on its matching `*-abstract` are explicitly
selected project conventions, not universal defaults. Do not assume a test
runner, build graph, or package-publishing workflow.

## .NET and Visual Studio

Support `.sln` and `.slnx` through official CLI operations. Keep project
creation, discovery, build, test, solution membership, project references and
NuGet add/remove/query independently reusable. Return absolute project paths.
Removal from a solution or references never deletes the referenced project.
Prefer machine-readable CLI output. Preserve central package management,
solution folders and existing build settings. Follow .NET 10 defaults while
allowing explicitly requested target frameworks.

Specialized library and xUnit creation compose generic project creation; reuse
`Add-NuGetPackage.ps1` for AwesomeAssertions (the established default is 9.6.0,
unless explicitly changed). For affected builds, separate Git changes,
project ownership mapping, dependency/dependent analysis, selection and build
execution. Account for transitive dependents, shared props/targets, configuration
and deleted inputs. Broaden or stop when impact is unknown; do not silently
assume that building only changed source directories is sufficient.

## Query and concat

Keep file traversal, include/exclude filters, regex/grep matching, content
reading and output writing separate. Prefer structured search results with
path and location. Keep reusable regex patterns in templates. Compose the root `concat.ps1` from traversal, selection and writer fragments. Concat must produce
stable ordering and file boundaries; exclude `.git`, `node_modules`, generated
build output, actual NuGet package caches, credentials, sensitive configuration
and the output file itself. Do not exclude the entire `packages/` source tree.
Do not scan unrelated directories or automatically send source to external APIs. Filename exclusions are not secret detection; review snapshots before sharing.

## Microsoft Graph and Entra (proposed extension)

Keep Graph transport/authentication/paging/metadata infrastructure separate
from Entra domain policy. Prefer official Graph SDK operations where available.
For template-driven API requests, resolve and validate structured parameters
separately from the executor; validate allowed Graph destinations and continuation
links. Keep delta state bound to tenant, resource and query. Do not return a
partial page as a complete inventory. Distinguish direct and transitive memberships.

Use an explicit tenant and least-privilege permissions. Keep app registrations,
service principals, requested API permissions and actual grants distinct.
Discover and validate app-registration template versions before mutation. Plans
must be reviewable; map the tenant and stable registration key to the actual
application object ID, not merely the display name. Separate owner management,
credential operations, requested permissions and consent. Prefer certificate or
federated authentication where appropriate. Validate redirect URIs, owners and
security policy; public clients must not receive client secrets. Never persist
or log secret values. Obtain explicit approval before live tenant changes or
privileged consent. Report partial provisioning and reconcile rather than
blindly retrying uncertain creates.


## PowerShell modules and certificates

Resolve explicit versions and repository names. Separate local presence checks
from repository queries, installation, updates and session import. Setup
installs pinned dependencies only when requested; never change repository trust
or execution policy implicitly. Keep certificate creation separate from Entra
registration, preserve non-exportable key defaults and do not test against a
live certificate store without approval.
