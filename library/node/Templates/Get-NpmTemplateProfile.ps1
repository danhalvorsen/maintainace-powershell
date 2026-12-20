#requires -Version 7.5
[CmdletBinding()]
param(
    [ValidatePattern('^[a-z][a-z0-9-]*$')][string]$Id,
    [ValidatePattern('^\d+\.\d+\.\d+$')][string]$Version = '1.0.0',
    [string]$TemplateRoot = (Join-Path $PSScriptRoot '../../templates')
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
$root = Get-FragmentPath $TemplateRoot -Existing
$catalog = Join-Path $root 'npm/profiles'
if (-not [IO.Directory]::Exists($catalog)) { throw "Profile catalog not found: $catalog" }

$seen = [Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
$profiles = @(
    foreach ($file in Get-ChildItem -LiteralPath $catalog -File -Filter '*.json' | Sort-Object Name -CaseSensitive) {
        $profile = Read-FragmentJson $file.FullName
        if ($profile.schemaVersion -ne 1 -or
            $profile.id -isnot [string] -or $profile.id -cnotmatch '^[a-z][a-z0-9-]*$' -or
            $profile.version -isnot [string] -or $profile.version -notmatch '^\d+\.\d+\.\d+$' -or
            $profile.kind -cnotin @('Workspace', 'Program', 'Module') -or
            $profile.description -isnot [string] -or [string]::IsNullOrWhiteSpace($profile.description)) {
            throw "Invalid npm profile descriptor: $($file.FullName)"
        }
        if (-not $seen.Add("$($profile.id)@$($profile.version)")) {
            throw "Duplicate npm profile: $($profile.id)@$($profile.version)"
        }
        $paths = @{}
        foreach ($key in @('manifest', 'config', 'entry')) {
            if (-not $profile.Contains($key)) { throw "Missing '$key': $($file.FullName)" }
            $value = $profile[$key]
            if ($key -eq 'entry' -and $profile.kind -eq 'Workspace' -and $null -eq $value) { continue }
            if ($value -isnot [string] -or [string]::IsNullOrWhiteSpace($value) -or
                [IO.Path]::IsPathRooted($value) -or ($value -split '[\\/]') -contains '..') {
                throw "Invalid template path '$key': $($file.FullName)"
            }
            $path = Join-Path $root $value
            if (-not [IO.File]::Exists($path)) {
                throw "Template file missing or linked: $path"
            }
            $null = Get-FragmentRelativePath -Root $root -Path $path -RejectLinks
            $paths[$key] = $path
        }
        $manifest = Read-FragmentJson $paths['manifest']
        $config = Read-FragmentJson $paths['config']
        if ($manifest.name -isnot [string] -or $config.compilerOptions -isnot [System.Collections.IDictionary]) {
            throw "Invalid manifest or TypeScript config: $($file.FullName)"
        }
        if ($profile.kind -eq 'Workspace') {
            if ($null -ne $profile.entry -or $manifest.workspaces -notcontains 'packages/*' -or
                $manifest.workspaces -notcontains 'application') { throw "Invalid workspace profile: $($file.FullName)" }
        } else {
            $expectedBase = if ($profile.kind -eq 'Module') { '../../base.tsconfig.json' } else { '../base.tsconfig.json' }
            if ($config.extends -cne $expectedBase -or $config.compilerOptions.rootDir -cnotin @('.', 'src') -or
                $config.compilerOptions.outDir -cne 'dist') { throw "Invalid TypeScript profile layout: $($file.FullName)" }
            if ($profile.kind -eq 'Module') {
                $prefix = if ($config.compilerOptions.rootDir -eq '.') { './dist/src' } else { './dist' }
                if ($manifest.exports['.'].types -cne "$prefix/index.d.ts" -or
                    $manifest.exports['.'].default -cne "$prefix/index.js") {
                    throw "Module exports do not match TypeScript output: $($file.FullName)"
                }
            }
        }
        [pscustomobject]@{
            Id = $profile.id; Version = $profile.version; Kind = $profile.kind
            Description = $profile.description; ManifestPath = $paths['manifest']
            ConfigPath = $paths['config']; EntryPath = $paths['entry']
        }
    }
)
if ($profiles.Count -eq 0) { throw "Empty npm profile catalog: $catalog" }
if (-not $Id) { $profiles; return }
$selected = @($profiles | Where-Object { $_.Id -ceq $Id -and $_.Version -ceq $Version })
if ($selected.Count -ne 1) { throw "Npm profile not found: $Id@$Version" }
$selected[0]
