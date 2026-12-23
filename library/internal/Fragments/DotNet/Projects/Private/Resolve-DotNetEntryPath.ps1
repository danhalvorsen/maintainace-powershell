function Resolve-DotNetEntryPath {
    param([string]$Owner, [string]$Value)
    Resolve-PathFromBase (Get-PathPart $Owner -Part Parent) $Value -PortableSeparators
}
