function Assert-NpmWorkspaceName {
    param(
        [Parameter(Mandatory)][string]$Root,
        [Parameter(Mandatory)][string]$Name,
        [Parameter(Mandatory)][string]$Target
    )
    $targetManifest = Join-Path $Target 'package.json'
    $comparison = Get-PathComparison
    $manifests = @(& (Join-Path $PSScriptRoot '../../../Get-NpmWorkspacePackage.ps1') -Root $Root -IncludeRoot)
    foreach ($manifest in $manifests) {
        if ([string]::Equals($manifest, $targetManifest, $comparison)) { continue }
        $package = Read-Json $manifest
        if ($package['name'] -ceq $Name) { throw "Package name already exists in workspace: $Name ($manifest)" }
    }
}
