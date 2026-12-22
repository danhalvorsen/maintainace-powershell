function Get-AzSubscriptionId {
    [CmdletBinding()]
    [OutputType([guid])]
    param([Parameter(ValueFromPipeline)][ValidateNotNull()][object]$Context)

    process {
        if (-not $PSBoundParameters.ContainsKey('Context')) { $Context = Get-ActiveAzContext }
        $id = [guid]::Empty
        if (-not [guid]::TryParse([string]$Context.Subscription.Id, [ref]$id) -or $id -eq [guid]::Empty) {
            throw 'Azure context does not identify a valid subscription ID.'
        }
        $id
    }
}
