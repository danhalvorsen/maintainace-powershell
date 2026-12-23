function Invoke-NpmCommand {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Path,
        [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string[]]$Arguments
    )

    process {
        $manifest = Get-NpmManifestPath $Path
        $folder = Get-PathPart $manifest -Part Parent
        if ($PSCmdlet.ShouldProcess($folder, "npm $($Arguments -join ' ')")) {
            Invoke-NativeCommand -Command npm -Arguments (@('--prefix', $folder) + $Arguments) -Verbose:($VerbosePreference -eq 'Continue') |
                ForEach-Object { Write-Verbose $_ }
            $manifest
        }
    }
}
