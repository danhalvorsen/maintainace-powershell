[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, ValueFromPipeline)]
    [string]$Path,

    [Parameter(Mandatory)]
    [string]$Template,

    [string]$Scope
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop

    $readJson = Join-Path $PSScriptRoot '../../folders/json/Read-JsonFile.ps1'
    $newJson = Join-Path $PSScriptRoot '../../folders/json/New-JsonFile.ps1'

    $Template = Get-Path $Template -Existing
}

process {
    $folder = Get-Path $Path -Existing
    $name = Get-PathPart $folder -Part FileName
    $target = Join-Path $folder 'package.json'

    if (-not (Test-FileSystemPath $target -Kind File)) {
        if ($PSCmdlet.ShouldProcess($target, 'Create package.json')) {
            $json = & $readJson -Path $Template

            $json['name'] = if ($Scope) {
                "$Scope/$name"
            } else {
                $name
            }

            $null = & $newJson -Path $target -Value $json
            $folder
        }
    } else {
        Write-Verbose "Preserved: $target"
        $folder
    }
}