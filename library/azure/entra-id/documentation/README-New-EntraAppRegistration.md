# New-EntraAppRegistration.ps1

## Description

Deploys a single-tenant Microsoft Graph application using the shipped
[Bicep template](../../../templates/bicep/azure-entra-id/app-registrations/single-tenant.bicep).
Choose a stable `UniqueName` for this registration: Bicep creates it on first
deployment and reconciles the declared properties on subsequent deployments with
the same key. This is not a create-only API. Display names are not identifiers.
No service principal, credential, app role, API permission or consent grant is
declared. Returns one object with the tenant ID, unique name, application object
ID and client ID; deployment and context errors terminate the operation.

Use an authenticated Az.Accounts session, Az.Resources with Bicep support, and
Bicep CLI 0.36.1 or later. First compilation needs access to the pinned Graph
extension in Microsoft's registry unless already cached. The caller needs
deployment rights at subscription scope and the appropriate
[Graph application deployment permissions](https://learn.microsoft.com/en-us/graph/templates/bicep/reference/applications).
No resource group is needed. The subscription and `DeploymentLocation` specify
where ARM records the Bicep deployment; the app registration belongs to the tenant.
The deployment location defaults to `norwayeast`. Pass `-DeploymentLocation` to override it.
Omitted tenant and subscription IDs are read from the same active Az context.
Supply either or both IDs to pin the intended target; a mismatch prevents deployment.
The command never signs in, switches subscriptions or installs tools.

## Samples

From the repository root, preview using the active context. Preview does not
query Graph or calculate a cloud diff. Supplying both IDs also allows preview
without an Az session.

```powershell
$target = @{
    UniqueName        = 'contoso-portal-dev'
    DisplayName       = 'Contoso Portal (Dev)'
}
.\library\azure\entra-id\New-EntraAppRegistration.ps1 @target -WhatIf
# When ready, replace -WhatIf with -Confirm to approve deployment.
```
