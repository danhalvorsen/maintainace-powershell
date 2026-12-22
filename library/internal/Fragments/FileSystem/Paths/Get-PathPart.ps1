function Get-PathPart {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Path,
        [ValidateSet('Name','BaseName','Extension','Parent')][string]$Part = 'Name'
    )

    process {
        $literal = [IO.Path]::TrimEndingDirectorySeparator($Path)
        switch ($Part) {
            'Name' {
                $name = [IO.Path]::GetFileName($literal)
                if ($name) { $name } else { [IO.Path]::GetPathRoot($literal) }
            }
            'BaseName'  { [IO.Path]::GetFileNameWithoutExtension($literal) }
            'Extension' { [IO.Path]::GetExtension($literal) }
            'Parent'    { [IO.Path]::GetDirectoryName($literal) }
        }
    }
}
