function New-GitChangeArchivePath {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$RepositoryRoot,
        [string]$DestinationPath
    )

    $root = Get-Path $RepositoryRoot -Existing
    if ($DestinationPath) {
        return (Get-NewOutputPath -Path $DestinationPath -Extension '.zip')
    }

    $name = Get-PathPart $root -Part Name
    $stamp = (Get-CurrentDateTime).ToString('yyyyMMdd-HHmmss-fff')
    $temporaryFolder = if ($env:TEMP) { $env:TEMP } else { (Get-PathPart $root -Part Parent) }
    Get-NewOutputPath -Path (Join-Path $temporaryFolder "$name-git-changes-$stamp.zip") -Extension '.zip'
}
