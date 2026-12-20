function Find-FragmentJsonParent {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][Collections.IDictionary]$Object,
        [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string[]]$Key,
        [switch]$Create,
        [switch]$AllowMissing
    )
    $parent = $Object
    for ($i = 0; $i -lt $Key.Count - 1; $i++) {
        $part = $Key[$i]
        if (-not $parent.Contains($part)) {
            if ($Create) {
                $parent[$part] = [Collections.Specialized.OrderedDictionary]::new([StringComparer]::Ordinal)
            } elseif ($AllowMissing) { return } else { throw "Missing JSON property: $part" }
        }
        if ($parent[$part] -isnot [Collections.IDictionary]) {
            throw "JSON property is not an object: $part"
        }
        $parent = $parent[$part]
    }
    return $parent
}
