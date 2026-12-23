function Get-CertificateStoreSubject {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Store,
        [Parameter(Mandatory)][string]$Subject
    )

    Get-ProviderChildItem $Store | Where-Object { $_.Subject -eq $Subject }
}
