function Get-NodePackageDependency {
    [CmdletBinding()]
    param([Parameter(Mandatory, Position = 0, ValueFromPipeline, ValueFromPipelineByPropertyName)][string]$ManifestPath)

    process {
        $path = Get-Path $ManifestPath
        $package = Read-Json $path
        foreach ($section in 'dependencies','devDependencies','peerDependencies','optionalDependencies') {
            if (-not $package.Contains($section)) { continue }
            $entries = $package[$section]
            if ($entries -isnot [Collections.IDictionary]) { throw "Expected an object for '$section' in '$path'." }
            foreach ($entry in $entries.GetEnumerator()) {
                if ($entry.Value -isnot [string]) { throw "Expected a version string for '$($entry.Key)' in '$section' in '$path'." }
                [pscustomobject]@{
                    ManifestPath = $path
                    ProjectName = $package['name']
                    Name = $entry.Key
                    RequestedVersion = $entry.Value
                    Section = $section
                }
            }
        }
    }
}
