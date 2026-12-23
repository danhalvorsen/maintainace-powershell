function Get-GitDotNetProjectFile {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$RepositoryPath)

    $root = Get-GitRoot $RepositoryPath
    $raw = Invoke-GitCommand -RepositoryPath $root -Arguments @(
        'ls-files','--cached','--others','--exclude-standard','-z','--'
        Get-DotNetProjectExtension -IncludeGeneric | ForEach-Object { ":(icase)*$_" }
    ) -Raw
    foreach ($relative in (Split-GitNullRecord $raw)) {
        if (($relative -split '/') | Where-Object { $_ -in 'bin','obj','artifacts','node_modules' }) { continue }
        $path = Join-Path $root $relative
        if (Test-FileSystemPath $path -Kind File) {
            $null = Get-RelativePath $root $path -RejectLinks
            $path
        }
    }
}
