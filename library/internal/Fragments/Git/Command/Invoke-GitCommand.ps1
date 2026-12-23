function Invoke-GitCommand {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$RepositoryPath,
        [Parameter(Mandatory)][string[]]$Arguments,
        [switch]$Raw
    )

    $directory = Get-Path $RepositoryPath -Existing
    if (-not (Test-FileSystemPath $directory -Kind Folder)) { throw "Not a directory: $directory" }
    Invoke-NativeCommand -Command git -Arguments (@('--no-pager','-C',$directory) + $Arguments) -Raw:$Raw
}
