function Set-DotNetProjectReference {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, ValueFromPipeline)][string]$Project,
        [Parameter(Mandatory)][string]$OldReference,
        [Parameter(Mandatory)][string]$NewReference
    )
    process {
        $path = Get-Project $Project
        $plan = Get-DotNetPathReplacementPlan $path $OldReference $NewReference
        if (-not $plan) { $path }
        elseif ($PSCmdlet.ShouldProcess($path, ($plan.Changes -join '; '))) {
            Set-DotNetRelocationPlan -Plan $plan -Confirm:$false
        }
    }
}
