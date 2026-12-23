#requires -Version 7.5
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$BaseFolder,
    [Parameter(Mandatory)][string]$ScriptPath,
    [hashtable]$ScriptParameters = @{},
    [switch]$Recurse
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
}

process {
    $scriptFile = Get-Path $ScriptPath -Existing
    if (-not (Test-FileSystemPath $scriptFile -Kind File)) { throw "Not a script file: $scriptFile" }
    $folders = @(& (Join-Path $PSScriptRoot 'Get-Folder.ps1') -Path $BaseFolder -Recurse:$Recurse)
    $command = Get-CommandInfo -Name $scriptFile
    $parameters = $ScriptParameters.Clone()
    if ($command.Parameters.ContainsKey('Verbose')) { $parameters['Verbose'] = ($VerbosePreference -eq 'Continue') }
    foreach ($folder in $folders) {
        Write-Verbose "Processing: $folder"
        Push-Location -LiteralPath $folder
        try { & $scriptFile @parameters }
        finally { Pop-Location }
    }
}
