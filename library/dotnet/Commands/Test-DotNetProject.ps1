function Test-DotNetProject {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Project,
        [switch]$NoRestore,
        [ValidateSet('quiet', 'minimal', 'normal', 'detailed', 'diagnostic')][string]$Verbosity
    )

    process {
        $path = Get-Project $Project -AllowExplicitProj
        $arguments = @('test', $path)
        if ($NoRestore) { $arguments += '--no-restore' }
        if ($PSBoundParameters.ContainsKey('Verbosity')) { $arguments += @('--verbosity', $Verbosity) }
        if ($PSCmdlet.ShouldProcess($path, 'Test .NET project')) {
            Invoke-NativeCommand -Verbose:($VerbosePreference -eq 'Continue') -Command dotnet -Arguments $arguments | ForEach-Object { Write-Verbose $_ }
            $path
        }
    }
}
