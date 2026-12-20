#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$Root,
    [Parameter(Mandatory)][AllowEmptyCollection()][string[]]$Paths,
    [Parameter(Mandatory)][string]$OutputPath
)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
$rootPath = Get-FragmentPath $Root -Existing
$output = Get-FragmentPath $OutputPath
$marker = '===== REPOSITORY CONTEXT ====='
$comparison = if ($IsWindows) { [StringComparer]::OrdinalIgnoreCase } else { [StringComparer]::Ordinal }
$seen = [Collections.Generic.HashSet[string]]::new($comparison)
$entries = @(foreach ($path in $Paths) {
    $full = Get-FragmentPath $path -Existing
    $relative = Get-FragmentRelativePath -Root $rootPath -Path $full -RejectLinks
    if (-not [IO.File]::Exists($full) -or $comparison.Equals($full, $output) -or -not $seen.Add($full)) {
        throw "Invalid, duplicate or output source: $full"
    }
    [pscustomobject]@{ Path = $full; Relative = $relative }
})
$index = [Collections.Generic.Dictionary[string,string]]::new([StringComparer]::Ordinal)
foreach ($entry in $entries) { $index.Add($entry.Relative, $entry.Path) }
$ordered = [string[]]@($index.Keys)
[Array]::Sort($ordered, [StringComparer]::Ordinal)
if ([IO.File]::Exists($output)) {
    $existing = [IO.File]::OpenText($output)
    try { if ($existing.ReadLine() -cne $marker) { throw "Refusing to overwrite a non-concat file: $output" } }
    finally { $existing.Dispose() }
}
if ($PSCmdlet.ShouldProcess($output, 'Write repository concatenation')) {
    $parent = [IO.Path]::GetDirectoryName($output)
    $null = [IO.Directory]::CreateDirectory($parent)
    $temporary = Join-Path $parent ([IO.Path]::GetRandomFileName())
    $created = $false
    try {
        $stream = [IO.File]::Open($temporary, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write, [IO.FileShare]::None)
        $created = $true
        try {
            $writer = [IO.StreamWriter]::new($stream, [Text.UTF8Encoding]::new($false))
            try {
                $writer.WriteLine($marker)
                $writer.WriteLine("Included files: $($ordered.Count)")
                $writer.WriteLine('Dependencies, generated output, and lockfiles are excluded.')
                $writer.WriteLine()
                $writer.WriteLine('===== FILE INDEX =====')
                foreach ($relative in $ordered) { $writer.WriteLine($relative) }
                $writer.WriteLine('===== END FILE INDEX =====')
                $writer.WriteLine()
                foreach ($relative in $ordered) {
                    $writer.WriteLine("===== BEGIN FILE: $relative =====")
                    $writer.WriteLine([IO.File]::ReadAllText($index[$relative]))
                    $writer.WriteLine("===== END FILE: $relative =====")
                    $writer.WriteLine()
                }
            } finally { $writer.Dispose() }
        } finally { $stream.Dispose() }
        [IO.File]::Move($temporary, $output, $true)
        [pscustomobject]@{ Path = $output; Count = $ordered.Count }
    } finally {
        if ($created -and [IO.File]::Exists($temporary)) { [IO.File]::Delete($temporary) }
    }
}
