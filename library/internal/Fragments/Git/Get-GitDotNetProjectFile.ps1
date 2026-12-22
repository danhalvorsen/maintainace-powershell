function Get-GitDotNetProjectFile {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$RepositoryPath)

    $root = Get-GitRoot $RepositoryPath
    $raw = Invoke-GitCommand -RepositoryPath $root -Arguments @(
        'ls-files','--cached','--others','--exclude-standard','-z','--',
        ':(icase)*.csproj',':(icase)*.fsproj',':(icase)*.vbproj',':(icase)*.proj'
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
