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
    $comparison = Get-PathComparison
    $comparer = Get-PathComparer
    $folders = foreach ($folder in $ModifiedFolder) {
        $full = Get-Path $folder -Existing
        if (-not (Test-FileSystemPath $full -Kind Folder)) { throw "Not a directory: $full" }
        Get-DirectoryPrefix $full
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
            $parent = Get-DirectoryPrefix (Get-PathPart $member -Part Parent)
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
        $directory = Get-PathPart $path -Part Parent
        $stage = New-StagingPath $directory -Extension (Get-PathPart $path -Part Extension)
        $layout = Set-PathExtension $stage '.slnx'
        $null = Copy-File -Path $path -Destination $stage
        try {
            $baseline = (Get-FileContentHash $stage).Hash
            if ($stage -ne $layout) {
                Invoke-NativeCommand -Command dotnet -Arguments @('sln', $stage, 'migrate') | Write-Verbose
            }
            $xml = [xml]::new()
            $xml.Load($layout)
            $placements = [Collections.Generic.Dictionary[string,string]]::new($comparer)
            foreach ($node in $xml.SelectNodes('/Solution/Project | /Solution/Folder/Project')) {
                $target = Resolve-PathFromBase $directory $node.GetAttribute('Path') -PortableSeparators
                $placements.Add($target, $node.ParentNode.GetAttribute('Name'))
            }
            foreach ($project in $selected) {
                if (-not $placements.ContainsKey($project)) { throw "Cannot determine solution folder for $project" }
                $group = $placements[$project].Trim('/')
                $placement = if ($group) { @{SolutionFolder = $group} } else { @{InRoot = $true} }
                $null = & (Join-Path $PSScriptRoot 'Remove-DotNetSolutionProject.ps1') -Solution $stage -Project $project -Confirm:$false
                $null = & (Join-Path $PSScriptRoot 'Add-DotNetSolutionProject.ps1') -Solution $stage -Project $project @placement -NoReferences -Confirm:$false
            }
            if ((Get-FileContentHash $path).Hash -ne $baseline) {
                throw "Solution changed during refresh; refusing to replace it: $path"
            }
            $null = Move-File -Path $stage -Destination $path -Overwrite
            $path
        } finally {
            if (Test-FileSystemPath $stage -Kind File) { $null = Remove-File $stage -Confirm:$false }
            if ($layout -ne $stage -and (Test-FileSystemPath $layout -Kind File)) { $null = Remove-File $layout -Confirm:$false }
        }
    }
}
