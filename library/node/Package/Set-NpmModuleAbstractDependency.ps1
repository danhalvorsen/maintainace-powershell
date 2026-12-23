[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)]
    [string]$Path,

    [ValidateSet('Runtime', 'Development')]
    [string]$Kind = 'Runtime',

    [string]$Version = 'workspace:*'
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop

    $setDependency = Join-Path $PSScriptRoot 'Set-NpmDependency.ps1'
    $getPackageName = Join-Path $PSScriptRoot 'Get-NpmPackageName.ps1'
}

process {
    $item = Get-Path $Path -Existing
    $folder = if (Test-FileSystemPath $item -Kind Folder) { $item } else { Get-PathPart $item -Part Parent }
    $name = Get-PathPart $folder -Part FileName
    if ($name -match '^(.+)-module$') {
        $baseName = $Matches[1]
        $abstractFolder = Join-Path (Get-PathPart $folder -Part Parent) "$baseName-abstract"
        if (-not (Test-FileSystemPath $abstractFolder -Kind Folder)) {
            throw "Abstract package not found: $abstractFolder"
        }

        [string]$dependencyName = & $getPackageName -Path $abstractFolder

        & $setDependency `
            -Path $folder `
            -Name $dependencyName `
            -Version $Version `
            -Kind $Kind `
            -WhatIf:$WhatIfPreference `
            -Verbose:($VerbosePreference -eq 'Continue')
    } else {
        Write-Verbose "Excluded: $name"
    }
}