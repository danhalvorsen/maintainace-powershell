#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$FolderName,
    [Parameter(Mandatory)][string[]]$Files
)

begin {
    $ErrorActionPreference = 'Stop'
}

process {
    if ($PSCmdlet.ShouldProcess($FolderName, 'Create folder with files')) {
        & (Join-Path $PSScriptRoot 'Insert-File.ps1') -Path $FolderName -Files $Files -Verbose:($VerbosePreference -eq 'Continue')
    }
}
