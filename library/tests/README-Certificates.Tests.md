# Certificates.Tests.ps1

## Description

Checks the canonical certificate fragment and old entry point have identical
parameter declarations and that the wrapper delegates. Parses scripts without
importing PKI or accessing a certificate store; no live certificate creation
is tested.

## Samples

From the repository root:

```powershell
pnpm test
```
