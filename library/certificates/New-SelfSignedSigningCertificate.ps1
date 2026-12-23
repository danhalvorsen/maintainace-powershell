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

    [datetime]$NotAfter = (Get-CurrentDateTime).AddMonths(6),

    [ValidateSet(2048, 3072, 4096)]
    [int]$KeyLength = 2048,

    [switch]$AllowAdditionalCertificate
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '../internal/Fragment.psm1') -Verbose:$false -ErrorAction Stop

if ($NotAfter -le (Get-CurrentDateTime)) {
    throw 'Certificate expiration must be in the future.'
}

$store = "Cert:\$StoreLocation\My"

$distinguishedName =
    [System.Security.Cryptography.X509Certificates.X500DistinguishedName]::new(
        $Subject
    )

$existing = @(Get-CertificateStoreSubject -Store $store -Subject $distinguishedName.Name)

if ($existing.Count -gt 0 -and -not $AllowAdditionalCertificate) {
    throw "A certificate with subject '$Subject' already exists. Specify -AllowAdditionalCertificate for deliberate creation of another certificate."
}

if ($PSCmdlet.ShouldProcess("$store | $Subject", 'Create certificate')) {

    Write-Verbose "Creating certificate: $Subject"

    New-SigningCertificate -Subject $Subject -Store $store -KeyLength $KeyLength -NotAfter $NotAfter
}
