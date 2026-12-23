function Find-RelocatedProject {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$MissingPath,
        [Parameter(Mandatory)][string[]]$SearchFolder
    )
    $match = Resolve-RelocationMatch $MissingPath (Get-RelocationFileIndex $SearchFolder)
    if ($match) { Get-Project $match }
}
