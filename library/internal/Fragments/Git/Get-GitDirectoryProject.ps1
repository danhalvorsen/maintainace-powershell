function Get-GitDirectoryProject {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Root,
        [Parameter(Mandatory)][string]$Directory,
        [ValidateSet('All','DotNet','Node')][string]$Type = 'All'
    )

    $location = Resolve-ContainedPath $Root $Directory
    $dir = $location.FullPath
    if (-not (Test-FileSystemPath $dir -Kind Folder)) { return }
    if ($location.RelativePath -ne '.') { $null = Get-RelativePath $Root $dir -RejectLinks }
    $manifests = @(
        if ($Type -ne 'Node') {
            Get-File -Path $dir -Pattern '*proj' | Where-Object { (Get-PathPart $_ -Part Extension) -in '.csproj','.fsproj','.vbproj','.proj' }
        }
        $pkg = Join-Path $dir 'package.json'
        if ($Type -ne 'DotNet' -and (Test-FileSystemPath $pkg -Kind File)) { $pkg }
    )
    foreach ($manifest in $manifests) {
        $file = Get-RelativePath $Root $manifest -RejectLinks
        $node = (Get-PathPart $manifest) -eq 'package.json'
        $name = if ($node) {
            $package = Read-Json $manifest
            if ($package.name) { $package.name } else { Get-PathPart $dir }
        } else { Get-PathPart $manifest -Part BaseName }
        [pscustomobject]@{
            Name = $name; Type = if ($node) { 'Node' } else { 'DotNet' }
            ProjectFile = $file; Directory = $location.RelativePath
        }
    }
}
