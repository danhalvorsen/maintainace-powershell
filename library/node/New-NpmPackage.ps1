#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Path,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Name,
    [Parameter(Mandatory)][ValidateSet('Workspace', 'Program', 'Module')][string]$Kind,
    [string]$Profile,
    [ValidatePattern('^\d+\.\d+\.\d+$')][string]$ProfileVersion = '1.0.0'
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop

    Import-Module (Join-Path $PSScriptRoot 'Internal/Npm.psd1') -DisableNameChecking -Verbose:$false -ErrorAction Stop
    $jsonRoot = Join-Path $PSScriptRoot '../folders/json'

    $repository = Split-Path -Parent $PSScriptRoot
    $filesystem = Join-Path $repository 'folders/actions'
    $getProfile = Join-Path $PSScriptRoot 'Templates/Get-NpmTemplateProfile.ps1'
}

process {
    Assert-NpmPackageName $Name
    $folder = Get-Path $Path
    $profileId = if ($Profile) { $Profile } else { $Kind.ToLowerInvariant() }
    $selected = & $getProfile -Id $profileId -Version $ProfileVersion
    if ($selected.Kind -cne $Kind) { throw "Profile '$profileId' is not for kind '$Kind'." }
    $manifest = Join-Path $folder 'package.json'
    $baseline = & (Join-Path $jsonRoot 'Read-JsonFile.ps1') -Path $selected.ManifestPath
    $baseline['name'] = $Name
    $config = $selected.ConfigPath
    $entry = $selected.EntryPath
    $configName = if ($Kind -eq 'Workspace') { 'base.tsconfig.json' } else { 'tsconfig.json' }

    if (Test-FileSystemPath $manifest -Kind File) {
        $existing = & (Join-Path $jsonRoot 'Read-JsonFile.ps1') -Path $manifest
        if ($existing['name'] -cne $Name) { throw "Existing package name differs: $manifest" }
        if ($Kind -eq 'Workspace' -and
            ($existing['workspaces'] -notcontains 'packages/*' -or $existing['workspaces'] -notcontains 'application')) {
            throw "Existing manifest does not define the required npm workspaces: $manifest"
        }
    }
    if ($PSCmdlet.ShouldProcess($folder, "Initialize npm $Kind package")) {
        $verbose = $VerbosePreference -eq 'Continue'
        $null = & (Join-Path $filesystem 'New-Folder.ps1') -Path $folder -Verbose:$verbose
        if (-not (Test-FileSystemPath $manifest -Kind File)) {
            $null = & (Join-Path $jsonRoot 'New-JsonFile.ps1') -Path $manifest -Value $baseline -Verbose:$verbose
        }
        $null = & (Join-Path $filesystem 'Copy-File.ps1') -Path $config `
            -Destination (Join-Path $folder $configName) -Verbose:$verbose
        if ($Kind -ne 'Workspace') {
            foreach ($child in @('src', 'test')) {
                $null = & (Join-Path $filesystem 'New-Folder.ps1') -Path (Join-Path $folder $child) -Verbose:$verbose
            }
            $null = & (Join-Path $filesystem 'Copy-File.ps1') -Path $entry `
                -Destination (Join-Path $folder 'src/index.ts') -Verbose:$verbose
        }
        $manifest
    }
}
