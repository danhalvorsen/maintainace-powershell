function Get-PathPart {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Path,
        [ValidateSet('Name','FileName','BaseName','Extension','Parent','Root')][string]$Part = 'Name',
        [switch]$PreserveTrailingSeparator
    )

    process {
        $literal = if ($PreserveTrailingSeparator) { $Path } else { [IO.Path]::TrimEndingDirectorySeparator($Path) }
        switch ($Part) {
            'Name' {
                $name = [IO.Path]::GetFileName($literal)
                if ($name) { $name } else { [IO.Path]::GetPathRoot($literal) }
            }
            'FileName'  { [IO.Path]::GetFileName($literal) }
            'BaseName'  { [IO.Path]::GetFileNameWithoutExtension($literal) }
            'Extension' { [IO.Path]::GetExtension($literal) }
            'Parent'    { [IO.Path]::GetDirectoryName($literal) }
            'Root'      { [IO.Path]::GetPathRoot($literal) }
        }
    }
}
