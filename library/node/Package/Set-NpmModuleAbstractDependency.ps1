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

    $setDependency = Join-Path $PSScriptRoot 'Set-NpmDependency.ps1'
    $getPackageName = Join-Path $PSScriptRoot 'Get-NpmPackageName.ps1'
}

process {
    $item = Get-Item -LiteralPath $Path

    $folder = if ($item.PSIsContainer) {
        $item
    } else {
        $item.Directory
    }

    if ($folder.Name -match '^(.+)-module$') {
        $baseName = $Matches[1]

        $abstractFolder = Join-Path `
            $folder.Parent.FullName "$baseName-abstract"

        if (-not (Test-Path -LiteralPath $abstractFolder -PathType Container)) {
            throw "Abstract package not found: $abstractFolder"
        }

        [string]$dependencyName = & $getPackageName -Path $abstractFolder

        & $setDependency `
            -Path $folder.FullName `
            -Name $dependencyName `
            -Version $Version `
            -Kind $Kind `
            -WhatIf:$WhatIfPreference `
            -Verbose:($VerbosePreference -eq 'Continue')
    } else {
        Write-Verbose "Excluded: $($folder.Name)"
    }
}