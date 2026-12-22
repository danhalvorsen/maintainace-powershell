# Test-EntraInboundSamlFederationExample.ps1

## Description

Validates the shipped [inbound SAML federation example](../../../../../../../templates/bicep/azure-entra-id/external-identities/partner-federation/README.md)
against its expected Bicep snapshot. Takes no parameters or pipeline input.
Returns one `$true` on success; a missing Bicep CLI or snapshot mismatch is a
terminating error. Requires `bicep` on PATH with snapshot support (example
verified with 0.50.24). No Azure session, Graph call, deployment or installation
is involved. This checks example output, not whether a real partner is trusted.

## Samples

From the library root:

```powershell
.\tests\templates\bicep\azure-entra-id\external-identities\partner-federation\Test-EntraInboundSamlFederationExample.ps1 -Verbose
```
