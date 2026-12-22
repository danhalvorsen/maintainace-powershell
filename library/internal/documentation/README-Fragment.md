# Fragment.psm1

## Description

Composition root for shared capability functions after the fragment migration. Recursively validates one declaration per .ps1 file, rejects duplicate names, loads all definitions and exports non-Private functions. Private directory segments are excluded from the module export surface. Import this module rather than executing function-definition files directly.

## Samples

For Azure workflows, use [Assert-AzContext](../Fragments/Azure/documentation/README-Assert-AzContext.md)
to check an explicit target before passing the context to another command.
Use [Connect-AzSessionAccount](../Fragments/Azure/documentation/README-Connect-AzSessionAccount.md)
and [Disconnect-AzSessionAccount](../Fragments/Azure/documentation/README-Disconnect-AzSessionAccount.md)
when the workflow owns the account's process-scoped login lifecycle.
Use [Get-AccessibleAzSubscription](../Fragments/Azure/documentation/README-Get-AccessibleAzSubscription.md)
to discover subscriptions, [Get-ActiveAzContext](../Fragments/Azure/documentation/README-Get-ActiveAzContext.md)
to inspect active or saved contexts, and [Set-ActiveAzContext](../Fragments/Azure/documentation/README-Set-ActiveAzContext.md)
to explicitly switch subscriptions in this process.
Read just the [tenant ID](../Fragments/Azure/documentation/README-Get-AzTenantId.md)
or [subscription ID](../Fragments/Azure/documentation/README-Get-AzSubscriptionId.md)
when the next operation expects a GUID instead of a context object.
Use [Get-AzDeploymentLocation](../Fragments/Azure/documentation/README-Get-AzDeploymentLocation.md)
for the default ARM deployment region.
For directory administration, compose the [named Graph functions](../Fragments/Azure/graphApi/README.md)
directly. Each function delegates its request to the shared Graph executor.

Run samples from the library root. Replace example paths with your own.

### Import shared functions

```powershell
Import-Module .\internal\Fragment.psm1 -Verbose:$false
Get-Command -Module Fragment
```
