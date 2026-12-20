#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Project,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$PackageName
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $path = Get-FragmentProject $Project
    if ($PSCmdlet.ShouldProcess($path, "Remove NuGet package $PackageName")) {
        Invoke-FragmentCommand -Verbose:($VerbosePreference -eq 'Continue') -Command dotnet -Arguments @('package', 'remove', $PackageName, '--project', $path) |
            ForEach-Object { Write-Verbose $_ }
        $path
    }
}
