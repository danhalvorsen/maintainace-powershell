function Resolve-GitProject {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory,ValueFromPipeline,ValueFromPipelineByPropertyName)][Alias('FullName')][string[]]$Path,
        [Parameter(ValueFromPipelineByPropertyName)][string]$RepositoryPath = '.',
        [ValidateSet('All','DotNet','Node')][string]$Type = 'All'
    )

    begin {
        $comparer = if ($IsWindows) { [StringComparer]::OrdinalIgnoreCase } else { [StringComparer]::Ordinal }
        $roots = [Collections.Generic.Dictionary[string,string]]::new($comparer)
        $seen = [Collections.Generic.HashSet[string]]::new($comparer)
    }
    process {
        if (-not $roots.ContainsKey($RepositoryPath)) { $roots.Add($RepositoryPath,(Get-GitRoot $RepositoryPath)) }
        $root = $roots[$RepositoryPath]
        foreach ($item in $Path) {
            $candidate = Resolve-ContainedPath -Root $root -Path $item
            if ($candidate.RelativePath.Split([IO.Path]::DirectorySeparatorChar) -contains 'node_modules') { continue }
            $dir = if (Test-FileSystemPath $candidate.FullPath -Kind Folder) { $candidate.FullPath } else { Get-PathPart $candidate.FullPath -Part Parent }
            while ($dir) {
                $projects = @(Get-GitDirectoryProject -Root $root -Directory $dir -Type $Type)
                if ($projects.Count) {
                    foreach ($project in $projects) {
                        if ($seen.Add((Join-Path $root $project.ProjectFile))) { $project }
                    }
                    break
                }
                if ($comparer.Equals($dir,$root)) { break }
                $dir = Get-PathPart $dir -Part Parent
            }
        }
    }
}
