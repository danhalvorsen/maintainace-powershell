#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$Root,
    [Parameter(Mandatory)][AllowEmptyCollection()][string[]]$Paths,
    [Parameter(Mandatory)][string]$OutputPath
)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
$rootPath = Get-Path $Root -Existing
$output = Get-Path $OutputPath
$marker = '===== REPOSITORY CONTEXT ====='
$comparison = Get-PathComparer
$seen = [Collections.Generic.HashSet[string]]::new($comparison)
$entries = @(foreach ($path in $Paths) {
    $full = Get-Path $path -Existing
    $relative = Get-RelativePath -Root $rootPath -Path $full -RejectLinks
    if (-not (Test-FileSystemPath $full -Kind File) -or $comparison.Equals($full, $output) -or -not $seen.Add($full)) {
        throw "Invalid, duplicate or output source: $full"
    }
    [pscustomobject]@{ Path = $full; Relative = $relative }
})
$index = [Collections.Generic.Dictionary[string,string]]::new([StringComparer]::Ordinal)
foreach ($entry in $entries) { $index.Add($entry.Relative, $entry.Path) }
$ordered = [string[]]@($index.Keys)
[Array]::Sort($ordered, [StringComparer]::Ordinal)
if (Test-FileSystemPath $output -Kind File) {
    $current = Read-TextFile $output
    $first = ($current.Text -split "(`r`n|`n)", 2)[0]
    if ($first -cne $marker) { throw "Refusing to overwrite a non-concat file: $output" }
}
if ($PSCmdlet.ShouldProcess($output, 'Write repository concatenation')) {
    $parent = Get-PathPart $output -Part Parent
    $null = New-Folder $parent
    $lines = [Collections.Generic.List[string]]::new()
    $lines.Add($marker)
    $lines.Add("Included files: $($ordered.Count)")
    $lines.Add('Dependencies, generated output, and lockfiles are excluded.')
    $lines.Add('')
    $lines.Add('===== FILE INDEX =====')
    foreach ($relative in $ordered) { $lines.Add($relative) }
    $lines.Add('===== END FILE INDEX =====')
    $lines.Add('')
    foreach ($relative in $ordered) {
        $lines.Add("===== BEGIN FILE: $relative =====")
        $lines.Add((Read-TextFile $index[$relative]).Text)
        $lines.Add("===== END FILE: $relative =====")
        $lines.Add('')
    }
    $text = ($lines -join [Environment]::NewLine)
    if (-not $text.EndsWith([Environment]::NewLine)) { $text += [Environment]::NewLine }
    Write-TextFile -Path $output -Text $text -Mode CreateOrReplace
    [pscustomobject]@{ Path = $output; Count = $ordered.Count }
}
