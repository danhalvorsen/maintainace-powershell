#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$RepositoryPath = '.',
    [string]$DestinationPath,
    [ValidateSet('Optimal','Fastest','NoCompression')][string]$CompressionLevel = 'Optimal',
    [switch]$OpenOutputFolder
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop

$root = Get-GitRoot $RepositoryPath
$changes = @(Get-GitChangeArchiveRecord -RepositoryPath $root -NoRenames)
if ($changes.Count -eq 0) {
    Write-Verbose "No Git changes found in '$root'."
    return
}

$output = New-GitChangeArchivePath -RepositoryRoot $root -DestinationPath $DestinationPath
if (-not $PSCmdlet.ShouldProcess($output, "Archive $($changes.Count) Git change record(s)")) {
    return
}

$result = Export-ZipArchive -RepositoryRoot $root -ArchivePath $output -Changes $changes `
    -CompressionLevel $CompressionLevel -Confirm:$false
if ($OpenOutputFolder) {
    Open-FileSystemPath -Path (Get-PathPart $result.OutputPath -Part Parent) -Confirm:$false | Out-Null
}

$result
