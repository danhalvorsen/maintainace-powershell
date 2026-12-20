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
& (Join-Path $PSScriptRoot '../library/certificates/New-SelfSignedSigningCertificate.ps1') @PSBoundParameters
