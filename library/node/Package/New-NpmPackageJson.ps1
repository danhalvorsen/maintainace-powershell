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

    $readJson = Join-Path $PSScriptRoot '../../folders/json/Read-JsonFile.ps1'
    $newJson = Join-Path $PSScriptRoot '../../folders/json/New-JsonFile.ps1'

    $Template = (Resolve-Path -LiteralPath $Template).Path
}

process {
    $folder = (Resolve-Path -LiteralPath $Path).Path
    $name = Split-Path -Leaf $folder
    $target = Join-Path $folder 'package.json'

    if (-not (Test-Path -LiteralPath $target)) {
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