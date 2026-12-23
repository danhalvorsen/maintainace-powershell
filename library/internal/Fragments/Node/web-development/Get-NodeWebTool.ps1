function Get-NodeWebTool {
    [CmdletBinding()]
    param([Parameter(Mandatory, Position = 0, ValueFromPipeline, ValueFromPipelineByPropertyName)][string]$ManifestPath)

    process {
        Get-NodePackageDependency -ManifestPath $ManifestPath |
            Where-Object { $_.Name -cin 'vite','next','webpack' }
    }
}
