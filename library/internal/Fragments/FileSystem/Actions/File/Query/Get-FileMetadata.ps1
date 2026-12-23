function Get-FileMetadata {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)][ValidateNotNullOrEmpty()][string]$Path
    )

    process {
        $full = Get-Path $Path -Existing
        if (-not [IO.File]::Exists($full)) {
            if (Test-Path -LiteralPath $full) { throw "Wrong path type: $full" }
            throw "File not found: $full"
        }
        $item = Get-Item -LiteralPath $full -Force
        [pscustomobject]@{
            Path             = $item.FullName
            Name             = $item.Name
            Directory        = $item.DirectoryName
            Extension        = $item.Extension
            Length           = $item.Length
            LastWriteTimeUtc = $item.LastWriteTimeUtc
            CreationTimeUtc  = $item.CreationTimeUtc
            Attributes       = $item.Attributes
            IsReadOnly       = [bool]($item.Attributes -band [IO.FileAttributes]::ReadOnly)
            IsLink           = [bool]($item.Attributes -band [IO.FileAttributes]::ReparsePoint)
        }
    }
}
