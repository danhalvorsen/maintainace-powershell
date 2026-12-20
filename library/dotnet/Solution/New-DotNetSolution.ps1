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
    $target = Get-FragmentPath $Path
    $format = [IO.Path]::GetExtension($target).TrimStart('.').ToLowerInvariant()
    if ($format -notin @('sln', 'slnx')) { throw "Expected a .sln or .slnx path: $target" }
    if ([IO.File]::Exists($target)) {
        $target
    } elseif ($PSCmdlet.ShouldProcess($target, 'Create solution')) {
        Invoke-FragmentCommand -Verbose:($VerbosePreference -eq 'Continue') -Command dotnet -Arguments @('new', 'sln', '--name',
            [IO.Path]::GetFileNameWithoutExtension($target), '--output',
            [IO.Path]::GetDirectoryName($target), '--format', $format) |
            ForEach-Object { Write-Verbose $_ }
        Get-FragmentSolution $target
    }
}
