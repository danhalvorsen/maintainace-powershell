#requires -Version 7.5
BeforeAll {
    $module = Import-Module (Join-Path $PSScriptRoot '../../../../../internal/Fragment.psm1') -PassThru
    $tenant = [guid]::NewGuid()
    $group = [guid]::NewGuid()
    $member = [guid]::NewGuid()
}

Describe 'Catalog-driven Graph requests (offline)' {
    It 'accepts typed pipeline IDs and retains membership deletion safeguards through named functions' {
        & $module {
            param($tenant, $group, $member)
            $requests = [Collections.Generic.List[string]]::new()
            function Get-MgContext { [CmdletBinding()]param(); @{TenantId=$tenant; Environment='Global'} }
            function Invoke-MgGraphRequest {
                [CmdletBinding()]param($Method,$Uri,$OutputType)
                $requests.Add("$Method $Uri")
                if ($Method -eq 'GET') { @{id=$member} }
            }
            $user = $member | Get-GraphUser -TenantId $tenant
            $user.id | Should -Be $member
            $ref = [pscustomobject]@{GroupId=$group; MemberId=$member}
            $ref | Remove-GraphGroupMember -TenantId $tenant -WhatIf
            $requests.Count | Should -Be 1
            $ref | Remove-GraphGroupMember -TenantId $tenant -Confirm:$false
            $requests[1] | Should -Be "DELETE https://graph.microsoft.com/v1.0/groups/$group/members/$member/`$ref"
        } $tenant $group $member
    }

    It 'builds membership references and never substitutes deletion of an object' {
        & $module {
            param($group, $member)
            $ids = @{GroupId=$group; MemberId=$member}
            $add = Resolve-GraphOperation -Operation AddGroupMember -Ids $ids
            $add.Body['@odata.id'] | Should -Be "https://graph.microsoft.com/v1.0/directoryObjects/$member"
            $remove = Resolve-GraphOperation -Operation RemoveGroupMember -Ids $ids
            $remove.Uri | Should -Be "https://graph.microsoft.com/v1.0/groups/$group/members/$member/`$ref"
            $remove.Method | Should -Be 'DELETE'
        } $group $member
    }

    It 'rejects invalid identifiers and mutation bodies before preview' {
        { Invoke-GraphRequest -TenantId $tenant -Operation DeleteUser -Ids @{UserId='../me'} -WhatIf } | Should -Throw
        { Invoke-GraphRequest -TenantId $tenant -Operation UpdateDevice -Ids @{DeviceObjectId=$member} -WhatIf } | Should -Throw
        @(Invoke-GraphRequest -TenantId $tenant -Operation DeleteUser -Ids @{UserId=$member} -WhatIf).Count | Should -Be 0
    }

    It 'resumes a delta batch only for the same tenant and resource' {
        & $module {
            param($tenant)
            function Get-MgContext { [CmdletBinding()]param(); @{TenantId=$tenant; Environment='Global'} }
            function Invoke-MgGraphRequest {
                [CmdletBinding()]param($Method,$Uri,$OutputType)
                $base = 'https://graph.microsoft.com/v1.0/users/delta'
                switch ($Uri) {
                    $base { @{value=@(@{id='one'}); '@odata.nextLink'="${base}?page=2"} }
                    "${base}?page=2" { @{value=@(@{id='two'}); '@odata.deltaLink'="${base}?cursor=2"} }
                    "${base}?cursor=2" { @{value=@(); '@odata.deltaLink'="${base}?cursor=3"} }
                    default { throw 'Unexpected test request' }
                }
            }
            $first = Invoke-GraphRequest -TenantId $tenant -Operation GetUsersDelta
            ($first.Items.id -join ',') | Should -Be 'one,two'
            $next = Invoke-GraphRequest -TenantId $tenant -Operation GetUsersDelta -Checkpoint $first.Checkpoint
            $next.Items.Count | Should -Be 0
            { Invoke-GraphRequest -TenantId $tenant -Operation GetGroupsDelta -Checkpoint $next.Checkpoint } | Should -Throw
            { Invoke-GraphRequest -TenantId ([guid]::NewGuid()) -Operation GetUsersDelta -Checkpoint $next.Checkpoint } | Should -Throw
            $next.Checkpoint.DeltaLink = 'https://other.example/users/delta?cursor=3'
            { Invoke-GraphRequest -TenantId $tenant -Operation GetUsersDelta -Checkpoint $next.Checkpoint } | Should -Throw
        } $tenant
    }
}
