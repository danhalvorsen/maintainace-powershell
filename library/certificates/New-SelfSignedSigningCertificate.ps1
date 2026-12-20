#Requires -Version 7.5
#Requires -Modules PKI

[CmdletBinding(SupportsShouldProcess)]
[OutputType([System.Security.Cryptography.X509Certificates.X509Certificate2])]
param(
    [Parameter(Mandatory, Position = 0)]
    [ValidateNotNullOrEmpty()]
    [string]$Subject,

    [ValidateSet('CurrentUser', 'LocalMachine')]
    [string]$StoreLocation = 'CurrentUser',

    [datetime]$NotAfter = (Get-Date).AddMonths(6),

    [ValidateSet(2048, 3072, 4096)]
    [int]$KeyLength = 2048,

    [switch]$AllowAdditionalCertificate
)

$ErrorActionPreference = 'Stop'

if ($NotAfter -le (Get-Date)) {
    throw 'Certificate expiration must be in the future.'
}

$store = "Cert:\$StoreLocation\My"

$distinguishedName =
    [System.Security.Cryptography.X509Certificates.X500DistinguishedName]::new(
        $Subject
    )

$existing = @(
    Get-ChildItem -LiteralPath $store |
        Where-Object { $_.Subject -eq $distinguishedName.Name }
)

if ($existing.Count -gt 0 -and -not $AllowAdditionalCertificate) {
    throw "A certificate with subject '$Subject' already exists. Specify -AllowAdditionalCertificate for deliberate creation of another certificate."
}

if ($PSCmdlet.ShouldProcess("$store | $Subject", 'Create certificate')) {

    Write-Verbose "Creating certificate: $Subject"

    PKI\New-SelfSignedCertificate `
        -Type Custom `
        -Subject $Subject `
        -CertStoreLocation $store `
        -KeyAlgorithm RSA `
        -KeyLength $KeyLength `
        -KeyUsage DigitalSignature `
        -KeyExportPolicy NonExportable `
        -HashAlgorithm SHA256 `
        -NotAfter $NotAfter
}
