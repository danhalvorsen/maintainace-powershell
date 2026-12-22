#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][ValidateNotNullOrWhiteSpace()][string]$DisplayName,
    [Parameter(Mandatory)][ValidateNotNullOrWhiteSpace()][string]$UniqueName,
    [ValidateScript({ $_ -ne [guid]::Empty })][guid]$TenantId,
    [ValidateScript({ $_ -ne [guid]::Empty })][guid]$SubscriptionId,
    [ValidateNotNullOrWhiteSpace()][string]$DeploymentLocation
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
if (-not $PSBoundParameters.ContainsKey('DeploymentLocation')) {
    $DeploymentLocation = Get-AzDeploymentLocation
}
$template = Get-Path -Path (Join-Path $PSScriptRoot '../../templates/bicep/azure-entra-id/app-registrations/single-tenant.bicep') -Existing
$needsTenantId = -not $PSBoundParameters.ContainsKey('TenantId')
$needsSubscriptionId = -not $PSBoundParameters.ContainsKey('SubscriptionId')
# A preview with both IDs supplied does not require an Azure session.
if ($needsTenantId -or $needsSubscriptionId -or -not $WhatIfPreference) {
    $context = Get-ActiveAzContext
}
if ($needsTenantId) { $TenantId = Get-AzTenantId -Context $context }
if ($needsSubscriptionId) { $SubscriptionId = Get-AzSubscriptionId -Context $context }

$targetDescription = "tenant $TenantId; deployment subscription $SubscriptionId ($DeploymentLocation)"
if (-not $PSCmdlet.ShouldProcess($targetDescription, "Deploy single-tenant app '$DisplayName' (uniqueName: $UniqueName)")) {
    return
}
$validatedContext = Assert-AzContext -Context $context -TenantId $TenantId -SubscriptionId $SubscriptionId
$deployment = New-AzSubscriptionDeployment -Name "entra-app-$([guid]::NewGuid().ToString('N'))" `
    -Location $DeploymentLocation -DefaultProfile $validatedContext -TemplateFile $template `
    -TemplateParameterObject @{ displayName = $DisplayName; uniqueName = $UniqueName } -ErrorAction Stop
if ($deployment.ProvisioningState -ne 'Succeeded') {
    throw "Application deployment did not succeed: $($deployment.ProvisioningState)"
}
$objectId = [guid]$deployment.Outputs.applicationObjectId.Value
$clientId = [guid]$deployment.Outputs.clientId.Value
if ($objectId -eq [guid]::Empty -or $clientId -eq [guid]::Empty) {
    throw 'Deployment did not return valid application object and client IDs.'
}
[pscustomobject]@{
    TenantId = $TenantId
    UniqueName = $UniqueName
    ApplicationObjectId = $objectId
    ClientId = $clientId
}
