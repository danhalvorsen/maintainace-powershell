#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param(
    [Parameter(Mandatory, ValueFromPipeline)][ValidateNotNullOrWhiteSpace()][string]$SourcePath,
    [Parameter(Mandatory)][ValidateNotNullOrWhiteSpace()][string]$ServerName,
    [Parameter(Mandatory)][ValidateNotNullOrWhiteSpace()][string]$DatabaseName
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $path = Get-Path $SourcePath -Existing
    if ((Get-PathPart $path -Part Extension) -ne '.bacpac' -or -not (Test-FileSystemPath $path -Kind File)) {
        throw "Expected an existing .bacpac file: $path"
    }
    if ($PSCmdlet.ShouldProcess("$ServerName / $DatabaseName", "Import schema and data from $path")) {
        $arguments = @('/Action:Import', "/SourceFile:$path", "/TargetServerName:$ServerName", "/TargetDatabaseName:$DatabaseName")
        Invoke-NativeCommand -Command sqlpackage -Arguments $arguments | ForEach-Object { Write-Verbose $_ }
        [pscustomobject]@{ ServerName = $ServerName; DatabaseName = $DatabaseName; SourcePath = $path }
    }
}
