function Remove-DotNetProjectReference {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Project,
        [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string[]]$Reference
    )

    process {
        $path = Get-Project $Project
        $references = @($Reference | ForEach-Object { Get-Path $_ })
        if ($PSCmdlet.ShouldProcess($path, 'Remove project references')) {
            Invoke-NativeCommand -Verbose:($VerbosePreference -eq 'Continue') -Command dotnet -Arguments (@('reference', 'remove') + $references + @('--project', $path)) |
                ForEach-Object { Write-Verbose $_ }
            $path
        }
    }
}
