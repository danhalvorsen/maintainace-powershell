# Get-NpmTemplateProfile.ps1

## Description

Lists validated NPM profile records, or selects one exact Id and Version. Descriptors under npm/profiles bind a package manifest, TypeScript config and optional entry source to a known package kind. Uses strict JSON, checks duplicate identities, relative file references and matching module exports. Name is the only bound input for Npm initialization; existing files are not changed. TemplateRoot defaults to library/templates.

## Samples

From the repository root:

```powershell
.\library\node\Templates\Get-NpmTemplateProfile.ps1
.\library\node\Templates\Get-NpmTemplateProfile.ps1 -Id module-src-root -Version 1.0.0
```
