# AzureContext.Tests.ps1

## Description

Offline tests for context identity, pipeline output, mismatches and missing
subscription data. Authentication cases use local provider doubles to check
interactive and device-code login, targeted logout, and preview behavior.
No Az installation or login is required.
ID lookup tests cover pipeline inputs, tenant-only contexts and invalid IDs.
Subscription and context tests cover tenant-filtered discovery, explicit
profile forwarding, process-scoped switching, and preview without a switch.

## Samples

From the repository root with the pinned Pester dependency installed:

```powershell
Invoke-Pester .\library\tests\internal\Fragments\Azure\AzureContext.Tests.ps1
```
