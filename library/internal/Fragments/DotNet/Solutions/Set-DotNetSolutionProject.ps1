function Set-DotNetSolutionProject {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, ValueFromPipeline)][string]$Solution,
        [Parameter(Mandatory)][string]$OldProject,
        [Parameter(Mandatory)][string]$NewProject
    )
    process {
        $path = Get-Solution $Solution
        $plan = Get-DotNetPathReplacementPlan $path $OldProject $NewProject
        if (-not $plan) { $path }
        elseif ($PSCmdlet.ShouldProcess($path, ($plan.Changes -join '; '))) {
            Set-DotNetRelocationPlan -Plan $plan -Confirm:$false
        }
    }
}
