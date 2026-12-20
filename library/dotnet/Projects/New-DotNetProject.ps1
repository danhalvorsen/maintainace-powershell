#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Path,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Type,
    [string]$Name,
    [string]$Framework = 'net10.0',
    [ValidateSet('C#', 'F#', 'VB')][string]$Language = 'C#',
    [switch]$Restore
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $folder = Get-FragmentPath $Path
    $projectName = if ($Name) { $Name } else { [IO.Path]::GetFileName([IO.Path]::TrimEndingDirectorySeparator($folder)) }
    if ([string]::IsNullOrWhiteSpace($projectName) -or $projectName.IndexOfAny([IO.Path]::GetInvalidFileNameChars()) -ge 0 -or
        $projectName -in @('.', '..') -or $projectName -match '[\\/]') { throw "Invalid project name: $projectName" }
    $extension = switch ($Language) { 'C#' { '.csproj' } 'F#' { '.fsproj' } 'VB' { '.vbproj' } }
    $target = Join-Path $folder ($projectName + $extension)
    if ([IO.File]::Exists($target)) {
        Write-Verbose "Preserved existing project: $target"
        $target
    } elseif ($PSCmdlet.ShouldProcess($target, "Create $Type project")) {
        $arguments = @('new', $Type, '--name', $projectName, '--output', $folder, '--language', $Language)
        if ($Framework) { $arguments += @('--framework', $Framework) }
        if (-not $Restore) { $arguments += '--no-restore' }
        Invoke-FragmentCommand -Verbose:($VerbosePreference -eq 'Continue') -Command dotnet -Arguments $arguments | ForEach-Object { Write-Verbose $_ }
        Get-FragmentProject $target
    }
}
