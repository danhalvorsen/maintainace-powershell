#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory, Position = 0, ValueFromPipeline)][string]$Solution,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string[]]$ModifiedFolder,
    [switch]$RepairOnly
)

begin {
    $ErrorActionPreference = 'Stop'
    Import-Module (Join-Path $PSScriptRoot '../../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop
    $comparison = if ($IsWindows) { [StringComparison]::OrdinalIgnoreCase } else { [StringComparison]::Ordinal }
    $comparer = if ($IsWindows) { [StringComparer]::OrdinalIgnoreCase } else { [StringComparer]::Ordinal }
    $folders = foreach ($folder in $ModifiedFolder) {
        $full = Get-Path $folder -Existing
        if (-not [IO.Directory]::Exists($full)) { throw "Not a directory: $full" }
        $full.TrimEnd([IO.Path]::DirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar
    }
}

process {
    $path = Get-Solution $Solution
    $plan = @(Get-DotNetRelocationPlan -Solution $path -SearchFolder $folders)
    if ($plan.Count) {
        if ($PSCmdlet.ShouldProcess($path, ($plan.Changes -join [Environment]::NewLine))) {
            $null = Set-DotNetRelocationPlan -Plan $plan -Confirm:$false
            $path
        }
        return
    }
    if ($RepairOnly) {
        $path
        return
    }
    $members = @(& (Join-Path $PSScriptRoot 'Get-DotNetSolutionProject.ps1') -Solution $path)
    $selected = [Collections.Generic.HashSet[string]]::new($comparer)
    foreach ($folder in $folders) {
        $nearest = 0
        $owners = @()
        foreach ($member in $members) {
            $parent = [IO.Path]::GetDirectoryName($member).TrimEnd([IO.Path]::DirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar
            if ($parent.StartsWith($folder, $comparison)) { [void]$selected.Add($member) }
            if ($folder.StartsWith($parent, $comparison) -and $parent.Length -ge $nearest) {
                if ($parent.Length -gt $nearest) { $owners = @(); $nearest = $parent.Length }
                $owners += $member
            }
        }
        $selected.UnionWith([string[]]$owners)
    }
    foreach ($project in $selected) { $null = Get-Project $project }
    if (-not $selected.Count) { $path }
    elseif ($PSCmdlet.ShouldProcess($path, "Remove and re-add projects: $($selected -join ', ')")) {
        # A sibling working copy preserves relative project paths and isolates failed CLI changes.
        $directory = [IO.Path]::GetDirectoryName($path)
        $stage = Join-Path $directory ("{0}{1}" -f [guid]::NewGuid(), [IO.Path]::GetExtension($path))
        $layout = [IO.Path]::ChangeExtension($stage, '.slnx')
        [IO.File]::Copy($path, $stage)
        try {
            $baseline = (Get-FileHash -LiteralPath $stage).Hash
            if ($stage -ne $layout) {
                Invoke-NativeCommand -Command dotnet -Arguments @('sln', $stage, 'migrate') | Write-Verbose
            }
            $xml = [xml]::new()
            $xml.Load($layout)
            $placements = [Collections.Generic.Dictionary[string,string]]::new($comparer)
            foreach ($node in $xml.SelectNodes('/Solution/Project | /Solution/Folder/Project')) {
                $relative = $node.GetAttribute('Path').Replace('\', [IO.Path]::DirectorySeparatorChar)
                $placements.Add([IO.Path]::GetFullPath($relative, $directory), $node.ParentNode.GetAttribute('Name'))
            }
            foreach ($project in $selected) {
                if (-not $placements.ContainsKey($project)) { throw "Cannot determine solution folder for $project" }
                $group = $placements[$project].Trim('/')
                $placement = if ($group) { @{SolutionFolder = $group} } else { @{InRoot = $true} }
                $null = & (Join-Path $PSScriptRoot 'Remove-DotNetSolutionProject.ps1') -Solution $stage -Project $project -Confirm:$false
                $null = & (Join-Path $PSScriptRoot 'Add-DotNetSolutionProject.ps1') -Solution $stage -Project $project @placement -NoReferences -Confirm:$false
            }
            if ((Get-FileHash -LiteralPath $path).Hash -ne $baseline) {
                throw "Solution changed during refresh; refusing to replace it: $path"
            }
            [IO.File]::Replace($stage, $path, [NullString]::Value)
            $path
        } finally {
            [IO.File]::Delete($stage)
            if ($layout -ne $stage) { [IO.File]::Delete($layout) }
        }
    }
}
