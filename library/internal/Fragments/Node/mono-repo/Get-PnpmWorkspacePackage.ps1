function Get-PnpmWorkspacePackage {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Root,
        [switch]$IncludeRoot,
        [ValidateNotNullOrEmpty()][ValidatePattern('^(?!.*\.\.\.)(?:@[\w.-]+/)?[\w.-]+$')][string[]]$WithDependentsOf
    )

    process {
        $folder = Get-NormalizedAbsolutePath (Get-Path $Root -Existing)
        if (-not (Test-FileSystemPath (Join-Path $folder 'pnpm-workspace.yaml') -Kind File)) {
            throw "Expected a pnpm workspace root containing pnpm-workspace.yaml: $folder"
        }
        $arguments = @(
            '--dir', $folder
            foreach ($name in $WithDependentsOf) { '--filter'; "...$name" }
            '--recursive', 'list', '--depth', '-1', '--json'
        )
        $lines = Invoke-NativeCommand -Command pnpm -Arguments $arguments
        $packages = ConvertFrom-Json -InputObject ($lines -join "`n") -NoEnumerate -DateKind String -ErrorAction Stop
        if ($packages -isnot [array]) { throw "Expected a JSON array from pnpm for workspace: $folder" }

        $comparison = if ($IsWindows) { [StringComparison]::OrdinalIgnoreCase } else { [StringComparison]::Ordinal }
        foreach ($package in $packages) {
            if ($package.path -isnot [string] -or -not $package.path) {
                throw "Missing package path in pnpm output for workspace: $folder"
            }
            $path = Get-NormalizedAbsolutePath $package.path
            if (-not $IncludeRoot -and $path.Equals($folder, $comparison)) { continue }
            [pscustomobject]@{
                Name = $package.name
                Version = $package.version
                Path = $path
                ManifestPath = Join-Path $path 'package.json'
                Private = $package.private
            }
        }
    }
}
