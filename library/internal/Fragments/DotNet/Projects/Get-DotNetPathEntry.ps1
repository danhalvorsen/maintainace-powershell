function Get-DotNetPathEntry {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Path, [Parameter(Mandatory)][string]$Text)

    $extension = Get-PathPart $Path -Part Extension
    if ($extension -eq '.sln') {
        $pattern = '(?m)^Project\("\{[^}]+\}"\)\s*=\s*"[^"\r\n]*",\s*"(?<path>[^"\r\n]+\.(?:cs|fs|vb)proj)"'
        foreach ($match in [regex]::Matches($Text, $pattern, 'IgnoreCase')) {
            $group = $match.Groups['path']
            [pscustomobject]@{ Value = $group.Value; Start = $group.Index; Length = $group.Length; Quote = '' }
        }
        return
    }

    # XML line information identifies the real attribute, not a matching comment or metadata string.
    $xml = [Xml.Linq.XDocument]::Parse($Text, [Xml.Linq.LoadOptions]::SetLineInfo)
    $solution = $extension -eq '.slnx'
    $element = if ($solution) { 'Project' } else { 'ProjectReference' }
    $attribute = if ($solution) { 'Path' } else { 'Include' }
    $starts = @(0; foreach ($newline in [regex]::Matches($Text, '\r\n|\r|\n')) { $newline.Index + $newline.Length })
    foreach ($node in $xml.Descendants($xml.Root.Name.Namespace + $element)) {
        if ($solution -and $node.Parent.Name.LocalName -notin @('Solution','Folder')) { continue }
        if (-not $solution -and $node.Parent.Name.LocalName -ne 'ItemGroup') { continue }
        $attr = $node.Attribute($attribute)
        if (-not $attr -or $attr.Value -notmatch '\.(cs|fs|vb)proj$') { continue }
        if (-not $solution -and $attr.Value -match '[$@%]\(|[*?;%]') { continue }
        $offset = $starts[$attr.LineNumber - 1] + $attr.LinePosition - 1
        $match = [regex]::Match($Text.Substring($offset), ('^{0}\s*=\s*(?<q>["''])(?<v>.*?)\k<q>' -f $attribute), 'Singleline')
        if (-not $match.Success) { throw "Cannot locate $attribute at ${Path}:$($attr.LineNumber)" }
        $group = $match.Groups['v']
        [pscustomobject]@{ Value = $attr.Value; Start = $offset + $group.Index; Length = $group.Length; Quote = $match.Groups['q'].Value }
    }
}
