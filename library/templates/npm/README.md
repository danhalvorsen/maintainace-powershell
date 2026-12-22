# NPM template profiles

Descriptors in profiles/ are discovered by
[Get-NpmTemplateProfile.ps1](../../node/Templates/documentation/README-Get-NpmTemplateProfile.md).
The version-1 contract has a stable id, exact version, kind, description,
manifest path, config path and entry path (null for workspaces). Paths are
relative to the template root. The initializer binds the validated Name to
the manifest's name field, copies the selected config and entry to their
standard destinations, and preserves existing files.

| ID | Version | Kind | Output |
| --- | --- | --- | --- |
| workspace | 1.0.0 | Workspace | Root manifest and base.tsconfig.json |
| program | 1.0.0 | Program | dist/src entry |
| module | 1.0.0 | Module | dist/src/index.js |
| module-src-root | 1.0.0 | Module | dist/index.js |

Choose exact versions. Add a new profile descriptor for a compatible layout;
do not overwrite an existing profile version to change its meaning. Existing
modules are not migrated by selecting a different profile.
