[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)]
    [string]$Path,

    [string[]]$ExcludeDirectories = @(
        'bin', 'obj', '.git', '.nuget', '.vs', 'node_modules'
    )
)

begin {
    $ErrorActionPreference = 'Stop'

    $getFile = Join-Path $PSScriptRoot '../../folders/actions/Get-File.ps1'
    $getSolutionProject = Join-Path $PSScriptRoot '../Solution/Get-DotNetSolutionProject.ps1'

    $extensions = @('.csproj', '.fsproj', '.vbproj')
}

process {
    $item = Get-Item -LiteralPath $Path

    if ($item.PSIsContainer) {
        & $getFile -Path $item.FullName -Recurse -Pattern '*proj' |
            Where-Object {
                $relative = [IO.Path]::GetRelativePath($item.FullName, $_)

                $excluded = ($relative -split '[\\/]') |
                    Where-Object { $_ -in $ExcludeDirectories }

                [IO.Path]::GetExtension($_) -in $extensions -and
                    -not $excluded
            }
    }
    elseif ($item.Extension -in @('.sln', '.slnx')) {
        & $getSolutionProject -Solution $item.FullName
    }
    elseif ($item.Extension -in $extensions) {
        $item.FullName
    }
    else {
        throw "Unsupported path: $Path"
    }
}