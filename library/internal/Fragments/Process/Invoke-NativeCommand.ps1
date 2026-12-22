function Invoke-NativeCommand {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Command,
        [Parameter(Mandatory)][string[]]$Arguments,
        [switch]$Raw
    )
    $executable = Get-Command -Name $Command -CommandType Application -ErrorAction Stop |
        Select-Object -First 1
    if ($Raw) {
        # Native-to-PowerShell pipelines split on newlines, even inside a Git -z pathname.
        $start = [Diagnostics.ProcessStartInfo]::new($executable.Source)
        $start.UseShellExecute = $false
        $start.RedirectStandardOutput = $true
        $start.StandardOutputEncoding = [Text.UTF8Encoding]::new($false,$true)
        $start.WorkingDirectory = $ExecutionContext.SessionState.Path.CurrentFileSystemLocation.ProviderPath
        foreach ($arg in $Arguments) { $start.ArgumentList.Add($arg) }
        $process = [Diagnostics.Process]::Start($start)
        try {
            $text = $process.StandardOutput.ReadToEnd()
            $process.WaitForExit()
            if ($process.ExitCode -ne 0) { throw "$Command failed with exit code $($process.ExitCode)." }
            return $text
        } finally { $process.Dispose() }
    }
    $output = & $executable.Source @Arguments
    $exitCode = $LASTEXITCODE
    if ($exitCode -ne 0) {
        $output | Select-Object -Last 20 | ForEach-Object { Write-Verbose $_ }
        throw "$Command failed with exit code $exitCode. Re-run with logging enabled for stdout diagnostics."
    }
    $output
}
