#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Project,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string[]]$Reference
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $path = Get-FragmentProject $Project
    $references = @($Reference | ForEach-Object { Get-FragmentPath $_ })
    if ($PSCmdlet.ShouldProcess($path, 'Remove project references')) {
        Invoke-FragmentCommand -Verbose:($VerbosePreference -eq 'Continue') -Command dotnet -Arguments (@('reference', 'remove') + $references + @('--project', $path)) |
            ForEach-Object { Write-Verbose $_ }
        $path
    }
}
