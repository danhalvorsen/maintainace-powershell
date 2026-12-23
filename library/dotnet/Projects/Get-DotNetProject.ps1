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

    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
    $getSolutionProject = Join-Path $PSScriptRoot '../Solution/Get-DotNetSolutionProject.ps1'

}

process {
    $full = Get-Path $Path -Existing

    if (Test-FileSystemPath $full -Kind Folder) {
        Get-File -Path $full -Recurse -Pattern '*proj' |
            Where-Object {
                $relative = Get-PathDifference $full $_

                $excluded = (Split-PortablePath $relative -SkipEmpty) |
                    Where-Object { $_ -in $ExcludeDirectories }

                -not $excluded -and (Test-DotNetProjectFileName $_)
            }
    }
    elseif ((Get-PathPart $full -Part Extension) -in @('.sln', '.slnx')) {
        & $getSolutionProject -Solution $full
    }
    elseif (Test-DotNetProjectFileName $full) {
        $full
    }
    else {
        throw "Unsupported path: $Path"
    }
}