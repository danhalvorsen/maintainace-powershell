function Assert-NpmWorkspaceName {
    param(
        [Parameter(Mandatory)][string]$Root,
        [Parameter(Mandatory)][string]$Name,
        [Parameter(Mandatory)][string]$Target
    )
    $targetManifest = Join-Path $Target 'package.json'
    $comparison = if ($IsWindows) { [StringComparison]::OrdinalIgnoreCase } else { [StringComparison]::Ordinal }
    $manifests = @(& (Join-Path $PSScriptRoot '../../../Get-NpmWorkspacePackage.ps1') -Root $Root -IncludeRoot)
    foreach ($manifest in $manifests) {
        if ([string]::Equals($manifest, $targetManifest, $comparison)) { continue }
        $package = Read-FragmentJson $manifest
        if ($package['name'] -ceq $Name) { throw "Package name already exists in workspace: $Name ($manifest)" }
    }
}
