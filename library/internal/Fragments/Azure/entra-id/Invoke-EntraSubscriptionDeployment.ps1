function Invoke-EntraSubscriptionDeployment {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Name,
        [Parameter(Mandatory)][string]$Location,
        [Parameter(Mandatory)]$Context,
        [Parameter(Mandatory)][string]$TemplateFile,
        [Parameter(Mandatory)][hashtable]$TemplateParameterObject
    )

    New-AzSubscriptionDeployment -Name $Name `
        -Location $Location -DefaultProfile $Context -TemplateFile $TemplateFile `
        -TemplateParameterObject $TemplateParameterObject -ErrorAction Stop
}
