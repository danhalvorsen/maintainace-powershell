# Get-GraphDeviceCompliancePolicies

## Description

Runs `GET /deviceManagement/deviceCompliancePolicies` for the supplied tenant. Emits each item after all pages succeed.
See the [shared Graph contract](../../documentation/README-Invoke-GraphRequest.md) for session, permission and error behavior.

## Samples

After importing the internal Fragment module:

```powershell
Get-GraphDeviceCompliancePolicies -TenantId $tenantId
```
