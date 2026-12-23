function Get-GitChangeArchiveRecord {
    [CmdletBinding()]
    param(
        [string]$RepositoryPath = '.',
        [switch]$NoRenames
    )

    foreach ($change in @(Get-GitChange -RepositoryPath $RepositoryPath -NoRenames:$NoRenames)) {
        [pscustomobject]@{
            Status = $change.Status
            Path = $change.Path
            Archived = $false
        }
    }
}
