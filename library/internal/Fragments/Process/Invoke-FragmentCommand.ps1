function Invoke-FragmentCommand {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Command,
        [Parameter(Mandatory)][string[]]$Arguments
    )
    $executable = Get-Command -Name $Command -CommandType Application -ErrorAction Stop |
        Select-Object -First 1
    $output = & $executable.Source @Arguments
    $exitCode = $LASTEXITCODE
    if ($exitCode -ne 0) {
        $output | Select-Object -Last 20 | ForEach-Object { Write-Verbose $_ }
        throw "$Command failed with exit code $exitCode. Re-run with logging enabled for stdout diagnostics."
    }
    $output
}
