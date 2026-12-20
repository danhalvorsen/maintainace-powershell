#requires -Version 7.5
[CmdletBinding(DefaultParameterSetName = 'Query', SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Project,
    [Parameter(Mandatory, ParameterSetName = 'AddPackage')][string]$AddPackage,
    [Parameter(ParameterSetName = 'AddPackage')][string]$Version,
    [Parameter(Mandatory, ParameterSetName = 'RemovePackage')][string]$RemovePackage,
    [Parameter(Mandatory, ParameterSetName = 'AddReference')][string[]]$AddReference,
    [Parameter(Mandatory, ParameterSetName = 'RemoveReference')][string[]]$RemoveReference,
    [Parameter(ParameterSetName = 'Query')][ValidateSet('Packages', 'References')][string]$Query = 'References',
    [Parameter(ParameterSetName = 'Query')][switch]$Restore,
    [Parameter(Mandatory, ParameterSetName = 'Build')][switch]$Build,
    [Parameter(Mandatory, ParameterSetName = 'Test')][switch]$Test
)

begin {
    $ErrorActionPreference = 'Stop'
}

process {
    $parameters = @{ Project = $Project; Verbose = ($VerbosePreference -eq 'Continue') }
    switch ($PSCmdlet.ParameterSetName) {
        'AddPackage' {
            $parameters.PackageName = $AddPackage
            $parameters.Version = $Version
            $operation = 'Nuget/Add-NuGetPackage.ps1'
        }
        'RemovePackage' {
            $parameters.PackageName = $RemovePackage
            $operation = 'Nuget/Remove-NuGetPackage.ps1'
        }
        'AddReference' {
            $parameters.Reference = $AddReference
            $operation = 'References/Add-DotNetProjectReference.ps1'
        }
        'RemoveReference' {
            $parameters.Reference = $RemoveReference
            $operation = 'References/Remove-DotNetProjectReference.ps1'
        }
        'Query' {
            if ($Query -eq 'Packages') {
                $operation = 'Nuget/Get-NuGetPackage.ps1'
                $parameters.Restore = $Restore
            } else { $operation = 'References/Get-DotNetProjectReference.ps1' }
        }
        'Build' { $operation = 'Build-DotNetProject.ps1' }
        'Test'  { $operation = 'Test-DotNetProject.ps1' }
    }
    if ($PSCmdlet.ParameterSetName -eq 'Query') {
        & (Join-Path $PSScriptRoot $operation) @parameters
    } elseif ($PSCmdlet.ShouldProcess($Project, $PSCmdlet.ParameterSetName)) {
        & (Join-Path $PSScriptRoot $operation) @parameters
    }
}
