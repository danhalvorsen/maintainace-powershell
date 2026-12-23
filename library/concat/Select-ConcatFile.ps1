#requires -Version 7.5
[CmdletBinding()]
[OutputType([string])]
param(
    [Parameter(Mandatory, ValueFromPipeline)][string]$Path,
    [Parameter(Mandatory)][string]$Root,
    [Parameter(Mandatory)][System.Collections.IDictionary]$Policy,
    [string]$OutputPath,
    [Alias('FileExtensionFilter')]
    [string[]]$FileExtension = @(),
    [string[]]$Include = @(),
    [string[]]$Exclude = @()
)

begin {
    $target = Join-Path $PSScriptRoot 'Query/Select-ConcatFile.ps1'
}

process {
    & $target -Path $Path -Root $Root -Policy $Policy -OutputPath $OutputPath `
        -FileExtension $FileExtension `
        -Include $Include -Exclude $Exclude -Verbose:($VerbosePreference -eq 'Continue')
}
