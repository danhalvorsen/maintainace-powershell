function Disconnect-AzSessionAccount {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, ValueFromPipeline)][ValidateNotNull()][object]$Context
    )

    process {
        if ([string]::IsNullOrWhiteSpace($Context.Account.Id)) {
            throw 'Supply an Azure context identifying the account to disconnect.'
        }
        if ($PSCmdlet.ShouldProcess($Context.Account.Id, 'Disconnect Azure account and its contexts for this process')) {
            $null = Disconnect-AzAccount -AzureContext $Context -Scope Process -Confirm:$false -ErrorAction Stop
        }
    }
}
