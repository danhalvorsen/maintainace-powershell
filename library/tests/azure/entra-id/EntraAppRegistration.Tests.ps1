#requires -Version 7.5
Describe 'Bicep app registration entry point' {
    BeforeAll {
        $entry = Join-Path $PSScriptRoot '../../../azure/entra-id/New-EntraAppRegistration.ps1'
        $target = @{
            DisplayName = 'Offline example'; UniqueName = 'offline-example'
            DeploymentLocation = 'westeurope'; TenantId = [guid]::NewGuid(); SubscriptionId = [guid]::NewGuid()
        }
        $client = [guid]::NewGuid()
        $application = [guid]::NewGuid()
        function New-AzSubscriptionDeployment {
            [CmdletBinding()]
            param($Name, $TemplateFile, $Location, $DefaultProfile, $TemplateParameterObject)
            if ($TemplateParameterObject.uniqueName -ne $target.UniqueName -or
                $TemplateParameterObject.displayName -ne $target.DisplayName -or
                $DefaultProfile.Tenant.Id -ne $target.TenantId -or
                -not (Test-Path -LiteralPath $TemplateFile -PathType Leaf)) { throw 'Incorrect deployment inputs' }
            $calls.Add($Location)
            @{ProvisioningState='Succeeded'; Outputs=@{applicationObjectId=@{Value=$application}; clientId=@{Value=$client}}}
        }
        Import-Module (Join-Path $PSScriptRoot '../../../internal/Fragment.psm1')
    }
    BeforeEach {
        $calls = [Collections.Generic.List[string]]::new()
        Mock Get-ActiveAzContext { @{ Tenant=@{Id=$target.TenantId}; Subscription=@{Id=$target.SubscriptionId} } }
    }
    It 'does not deploy on preview' {
        @(& $entry @target -WhatIf).Count | Should -Be 0
        $calls.Count | Should -Be 0
    }
    It 'returns the separate application and client identifiers' {
        $result = & $entry @target
        $result.ClientId | Should -Be $client
        $result.ApplicationObjectId | Should -Be $application
        $calls[0] | Should -Be $target.DeploymentLocation
        $calls.Count | Should -Be 1
    }
    It 'uses the active context when neither ID is supplied' {
        $result = & $entry -DisplayName $target.DisplayName -UniqueName $target.UniqueName
        $calls[0] | Should -Be 'norwayeast'
        $result.TenantId | Should -Be $target.TenantId
        $calls.Count | Should -Be 1
    }
    It 'does not deploy when an explicit tenant conflicts with the active subscription context' {
        { & $entry -DisplayName $target.DisplayName -UniqueName $target.UniqueName -DeploymentLocation $target.DeploymentLocation -TenantId ([guid]::NewGuid()) } |
            Should -Throw '*expected tenant*'
        $calls.Count | Should -Be 0
    }
}
