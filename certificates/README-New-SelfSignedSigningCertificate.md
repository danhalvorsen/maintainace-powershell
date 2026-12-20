# New-SelfSignedSigningCertificate.ps1

## Description

Compatibility entry point. Delegates all parameters (including WhatIf and Confirm) to the canonical certificate fragment under library/certificates. Requires Windows PKI; does not create credentials during a dry run.

## Samples

From the repository root:

```powershell
.\certificates\New-SelfSignedSigningCertificate.ps1 -Subject 'CN=GraphAutomation' -WhatIf
```
