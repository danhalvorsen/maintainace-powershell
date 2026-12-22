#requires -Version 7.5
BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '../../../../internal/Fragment.psm1') -ErrorAction Stop
    $tenant = [guid]::NewGuid()
    $subscription = [guid]::NewGuid()
    $context = [pscustomobject]@{
        Tenant = [pscustomobject]@{ Id = $tenant.ToString().ToUpperInvariant() }
        Subscription = [pscustomobject]@{ Id = $subscription.ToString() }
    }
}

Describe 'Subscription and context management' {
    BeforeAll {
        $azure = Join-Path $PSScriptRoot '../../../../internal/Fragments/Azure'
        . (Join-Path $azure 'Get-AccessibleAzSubscription.ps1')
        . (Join-Path $azure 'Get-ActiveAzContext.ps1')
        . (Join-Path $azure 'Set-ActiveAzContext.ps1')
        function Get-AzSubscription {
            [CmdletBinding()]param($TenantId, $DefaultProfile)
            if ($TenantId -ne $tenant.ToString() -or -not [object]::ReferenceEquals($DefaultProfile,$context)) {
                throw 'Expected an explicit tenant and profile'
            }
            $context.Subscription
        }
        function Get-AzContext {
            [CmdletBinding()]param([switch]$ListAvailable)
            if ($ListAvailable) { @{Tenant = @{Id = [guid]::Empty.ToString()}} }
            $context
        }
        function Set-AzContext {
            [CmdletBinding(SupportsShouldProcess)]param($Scope, $Tenant, $Subscription)
            if ($Scope -ne 'Process') { throw 'Unexpected scope' }
            $switches.Add($Subscription)
            $context
        }
    }

    It 'queries subscriptions against the supplied profile and tenant' {
        $result = $context | Get-AccessibleAzSubscription -TenantId $tenant
        [object]::ReferenceEquals($result, $context.Subscription) | Should -BeTrue
    }

    It 'reads typed IDs from supplied contexts without requiring both IDs' {
        $ids = @($context, @{ Tenant = @{ Id = $tenant } } | Get-AzTenantId)
        $ids.Count | Should -Be 2
        $ids[1] | Should -BeOfType ([guid])
        $ids[1] | Should -Be $tenant
        (@{ Subscription = $context.Subscription } | Get-AzSubscriptionId) | Should -Be $subscription
    }

    It 'rejects malformed or missing IDs' {
        { @{ Tenant = @{ Id = 'invalid' } } | Get-AzTenantId } | Should -Throw
        { @{ Tenant = $context.Tenant } | Get-AzSubscriptionId } | Should -Throw
    }
    It 'distinguishes active and saved contexts and filters on tenant' {
        @(Get-ActiveAzContext).Count | Should -Be 1
        @(Get-ActiveAzContext -ListAvailable).Count | Should -Be 2
        $result = Get-ActiveAzContext -ListAvailable -TenantId $tenant
        [object]::ReferenceEquals($result, $context) | Should -BeTrue
    }
    It 'skips switching during preview and validates the actual switch result' {
        $switches = [Collections.Generic.List[string]]::new()
        @(Set-ActiveAzContext -TenantId $tenant -SubscriptionId $subscription -WhatIf).Count | Should -Be 0
        $switches.Count | Should -Be 0
        $result = Set-ActiveAzContext -TenantId $tenant -SubscriptionId $subscription
        [object]::ReferenceEquals($result, $context) | Should -BeTrue
        { Set-ActiveAzContext -TenantId $tenant -SubscriptionId ([guid]::NewGuid()) } | Should -Throw '*expected subscription*'
    }
}

Describe 'Assert-AzContext' {
    It 'passes each original context through the pipeline' {
        $result = @($context, $context | Assert-AzContext -TenantId $tenant -SubscriptionId $subscription)
        $result.Count | Should -Be 2
        foreach ($item in $result) {
            [object]::ReferenceEquals($context, $item) | Should -BeTrue
        }

        Describe 'Process-scoped Azure authentication' {
            BeforeAll {
                # Shadow the provider locally so these tests cannot open a live session.
                $azure = Join-Path $PSScriptRoot '../../../../internal/Fragments/Azure'
                . (Join-Path $azure 'Connect-AzSessionAccount.ps1')
                . (Join-Path $azure 'Disconnect-AzSessionAccount.ps1')
                function Connect-AzAccount {
                    [CmdletBinding(SupportsShouldProcess)]
                    param($Tenant, $Subscription, $Scope, [switch]$SkipContextPopulation, [switch]$UseDeviceAuthentication)
                    if ($Scope -ne 'Process' -or -not $SkipContextPopulation -or $UseDeviceAuthentication -ne $device) {
                        throw 'Unexpected login options'
                    }
                    $calls.Add('login')
                    @{Context = @{Account = @{Id = 'fixture'}; Tenant = @{Id = $Tenant}; Subscription = @{Id = $Subscription}}}
                }
                function Disconnect-AzAccount {
                    [CmdletBinding(SupportsShouldProcess)]
                    param($AzureContext, $Scope)
                    if ($Scope -ne 'Process' -or $AzureContext.Account.Id -ne 'fixture') { throw 'Unexpected logout target' }
                    $calls.Add('logout')
                    'provider result'
                }
            }
            BeforeEach { $calls = [Collections.Generic.List[string]]::new() }

            It 'connects to the target and pipes the context to logout' {
                foreach ($device in @($false, $true)) {
                    $signedIn = Connect-AzSessionAccount -TenantId $tenant -SubscriptionId $subscription -UseDeviceAuthentication:$device
                    $signedIn.Tenant.Id | Should -Be $tenant.ToString()
                    $signedIn.Subscription.Id | Should -Be $subscription.ToString()
                    @($signedIn | Disconnect-AzSessionAccount).Count | Should -Be 0
                }
                ($calls -join ',') | Should -Be 'login,logout,login,logout'
            }
            It 'skips both provider calls on preview' {
                @(Connect-AzSessionAccount -TenantId $tenant -SubscriptionId $subscription -WhatIf).Count | Should -Be 0
                @{Account = @{Id = 'fixture'}} | Disconnect-AzSessionAccount -WhatIf
                $calls.Count | Should -Be 0
            }
        }
    }

    It 'rejects a matching subscription in an unexpected tenant' {
        { $context | Assert-AzContext -TenantId ([guid]::NewGuid()) -SubscriptionId $subscription } |
            Should -Throw '*expected tenant*'
    }

    It 'rejects an unexpected subscription in the right tenant' {
        { $context | Assert-AzContext -TenantId $tenant -SubscriptionId ([guid]::NewGuid()) } |
            Should -Throw '*expected subscription*'
    }

    It 'rejects a context without a subscription' {
        { @{ Tenant = $context.Tenant } | Assert-AzContext -TenantId $tenant -SubscriptionId $subscription } |
            Should -Throw '*valid subscription ID*'
    }
}
