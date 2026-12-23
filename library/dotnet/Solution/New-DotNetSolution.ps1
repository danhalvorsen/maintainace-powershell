#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Path
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $target = Get-Path $Path
    $format = (Get-PathPart $target -Part Extension -PreserveTrailingSeparator).TrimStart('.').ToLowerInvariant()
    if ($format -notin @('sln', 'slnx')) { throw "Expected a .sln or .slnx path: $target" }
    if (Test-FileSystemPath $target -Kind File) {
        $target
    } elseif ($PSCmdlet.ShouldProcess($target, 'Create solution')) {
        Invoke-NativeCommand -Verbose:($VerbosePreference -eq 'Continue') -Command dotnet -Arguments @('new', 'sln', '--name',
            (Get-PathPart $target -Part BaseName), '--output',
            (Get-PathPart $target -Part Parent), '--format', $format) |
            ForEach-Object { Write-Verbose $_ }
        Get-Solution $target
    }
}
