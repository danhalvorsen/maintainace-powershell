# New-SelfSignedSigningCertificate.ps1

## Description

Creates a self-signed RSA digital-signature certificate in the Windows personal certificate store. Requires PowerShell 7.5+, the PKI module and access to the selected store. Subject is an X.500 distinguished name; the default store is CurrentUser, default validity is six months, and the default key length is 2048 bits. Private keys are non-exportable. Existing matching subjects cause a terminating error unless AllowAdditionalCertificate is explicitly requested. Returns an X509Certificate2 on creation; a declined operation returns no certificate. The script does not register the certificate in Entra ID.

## Samples

From the repository root, preview creation without creating a credential:

```powershell
.\library\certificates\New-SelfSignedSigningCertificate.ps1 -Subject 'CN=GraphAutomation' -WhatIf
```
