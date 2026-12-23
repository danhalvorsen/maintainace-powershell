function Get-TreeFile {
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Root,
        [Alias('DirectoryFilter')]
        [string[]]$ExcludeDirectories = @(),
        [string[]]$ExcludeDirectoryContaining = @()
    )

    process {
        $directory = Get-Path $Root -Existing
        $rootItem = Get-Item -LiteralPath $directory -Force
        if (-not $rootItem.PSIsContainer -or ($rootItem.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "Expected an unlinked directory: $directory"
        }
        $pending = [Collections.Generic.Stack[string]]::new()
        $files = [Collections.Generic.List[string]]::new()
        $pending.Push($directory)
        while ($pending.Count -gt 0) {
            $current = $pending.Pop()
            $entries = @(Get-ChildItem -LiteralPath $current -Force)
            $excluded = $false
            if ($current -cne $directory) {
                foreach ($entry in $entries) {
                    if ($entry.PSIsContainer) { continue }
                    foreach ($pattern in $ExcludeDirectoryContaining) {
                        if ($entry.Name -like $pattern) { $excluded = $true; break }
                    }
                    if ($excluded) { break }
                }
            }
            if ($excluded) { continue }
            foreach ($entry in $entries) {
                if ($entry.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
                if ($entry.PSIsContainer) {
                    if ($entry.Name -notin $ExcludeDirectories) { $pending.Push($entry.FullName) }
                } else { $files.Add($entry.FullName) }
            }
        }
        $files.Sort([StringComparer]::Ordinal)
        $files.ToArray()
    }
}
