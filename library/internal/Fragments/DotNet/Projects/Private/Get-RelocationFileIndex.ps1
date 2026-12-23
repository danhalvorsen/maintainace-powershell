function Get-RelocationFileIndex {
    param([string[]]$SearchFolder)

    $comparer = if ($IsWindows) { [StringComparer]::OrdinalIgnoreCase } else { [StringComparer]::Ordinal }
    $index = [Collections.Generic.Dictionary[string,Collections.Generic.HashSet[string]]]::new($comparer)
    $SearchFolder | Get-TreeFile -ExcludeDirectories '.git','.vs','bin','obj','artifacts','node_modules' |
        ForEach-Object {
            $name = Get-PathPart $_
            if (-not $index.ContainsKey($name)) { $index[$name] = [Collections.Generic.HashSet[string]]::new($comparer) }
            $null = $index[$name].Add($_)
        }
    $index
}
