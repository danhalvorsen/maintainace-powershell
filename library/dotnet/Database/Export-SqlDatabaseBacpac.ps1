#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][ValidateNotNullOrWhiteSpace()][string]$ServerName,
    [Parameter(Mandatory)][ValidateNotNullOrWhiteSpace()][string]$DatabaseName,
    [Parameter(Mandatory, ValueFromPipeline)][ValidateNotNullOrWhiteSpace()][string]$TargetPath,
    [ValidateNotNullOrEmpty()][ValidateNotNullOrWhiteSpace()][string[]]$TableData
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $path = Get-NewOutputPath -Path $TargetPath -Extension '.bacpac'
    $scope = if ($TableData) { "data from: $($TableData -join ', ')" } else { 'all table data' }
    if ($PSCmdlet.ShouldProcess($path, "Export schema and $scope from $ServerName / $DatabaseName")) {
        $arguments = @('/Action:Export', "/SourceServerName:$ServerName", "/SourceDatabaseName:$DatabaseName",
            "/TargetFile:$path", '/OverwriteFiles:False')
        foreach ($table in $TableData) { $arguments += "/p:TableData=$table" }
        Invoke-NativeCommand -Command sqlpackage -Arguments $arguments | ForEach-Object { Write-Verbose $_ }
        if (-not (Test-FileSystemPath $path -Kind File)) { throw "SqlPackage completed without creating the BACPAC: $path" }
        $path
    }
}
