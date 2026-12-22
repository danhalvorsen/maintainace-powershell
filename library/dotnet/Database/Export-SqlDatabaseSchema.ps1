#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][ValidateNotNullOrWhiteSpace()][string]$ServerName,
    [Parameter(Mandatory)][ValidateNotNullOrWhiteSpace()][string]$DatabaseName,
    [Parameter(Mandatory, ValueFromPipeline)][ValidateNotNullOrWhiteSpace()][string]$TargetPath,
    [ValidateSet('File', 'Flat', 'ObjectType', 'Schema', 'SchemaObjectType', 'DacPac')]
    [string]$ExtractTarget = 'SchemaObjectType'
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $extension = switch ($ExtractTarget) { 'File' { '.sql' } 'DacPac' { '.dacpac' } }
    $path = Get-NewOutputPath -Path $TargetPath -Extension $extension
    if ($PSCmdlet.ShouldProcess($path, "Extract $ExtractTarget schema from $ServerName / $DatabaseName without table data")) {
        $arguments = @('/Action:Extract', "/SourceServerName:$ServerName", "/SourceDatabaseName:$DatabaseName",
            "/TargetFile:$path", "/p:ExtractTarget=$ExtractTarget", '/p:ExtractAllTableData=False', '/OverwriteFiles:False')
        Invoke-NativeCommand -Command sqlpackage -Arguments $arguments | ForEach-Object { Write-Verbose $_ }
        $exists = if ($extension) { [IO.File]::Exists($path) } else { [IO.Directory]::Exists($path) }
        if (-not $exists) { throw "SqlPackage completed without creating the expected $ExtractTarget destination: $path" }
        $path
    }
}
