#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Path,
    [string]$Name,
    [string]$ApplicationName = 'application',
    [string[]]$Modules = @(),
    [string]$ModuleProfile = 'module',
    [ValidatePattern('^\d+\.\d+\.\d+$')][string]$ModuleProfileVersion = '1.0.0'
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop

    Import-Module (Join-Path $PSScriptRoot 'Internal/Npm.psd1') -DisableNameChecking -Verbose:$false -ErrorAction Stop
    $jsonRoot = Join-Path $PSScriptRoot '../folders/json'
}

process {
    $folder = Get-FragmentPath $Path
    $workspaceName = if ($Name) { $Name } else { [IO.Path]::GetFileName([IO.Path]::TrimEndingDirectorySeparator($folder)) }
    Assert-NpmPackageName $workspaceName
    Assert-NpmPackageName $ApplicationName
    if ($workspaceName -ceq $ApplicationName) { throw 'Workspace and application names must be distinct.' }
    $names = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    $null = $names.Add($workspaceName)
    $null = $names.Add($ApplicationName)
    foreach ($module in $Modules) {
        Assert-NpmPackageName $module
        if ($module -cnotmatch '^[a-z0-9][a-z0-9._-]*$' -or -not $names.Add($module)) {
            throw "Invalid or duplicate module name: $module"
        }
    }
    if ($Modules.Count -gt 0) {
        $profile = & (Join-Path $PSScriptRoot 'Templates/Get-NpmTemplateProfile.ps1') -Id $ModuleProfile -Version $ModuleProfileVersion
        if ($profile.Kind -cne 'Module') { throw "Not a module profile: $ModuleProfile" }
    }
    if ($PSCmdlet.ShouldProcess($folder, 'Initialize npm workspace')) {
        $verbose = $VerbosePreference -eq 'Continue'
        $null = & (Join-Path $PSScriptRoot 'New-NpmPackage.ps1') -Path $folder -Name $workspaceName -Kind Workspace -Verbose:$verbose
        $null = & (Join-Path $PSScriptRoot '../folders/actions/New-Folder.ps1') -Path (Join-Path $folder 'packages') -Verbose:$verbose
        $null = & (Join-Path $PSScriptRoot 'New-NpmProgram.ps1') -Root $folder -Name $ApplicationName -Verbose:$verbose
        foreach ($module in $Modules) {
            $null = & (Join-Path $PSScriptRoot 'New-NpmModule.ps1') -Root $folder -Name $module -Profile $ModuleProfile -ProfileVersion $ModuleProfileVersion -Verbose:$verbose
        }
        $folder
    }
}
