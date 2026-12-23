function New-SigningCertificate {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Subject,
        [Parameter(Mandatory)][string]$Store,
        [Parameter(Mandatory)][int]$KeyLength,
        [Parameter(Mandatory)][datetime]$NotAfter
    )

    PKI\New-SelfSignedCertificate `
        -Type Custom `
        -Subject $Subject `
        -CertStoreLocation $Store `
        -KeyAlgorithm RSA `
        -KeyLength $KeyLength `
        -KeyUsage DigitalSignature `
        -KeyExportPolicy NonExportable `
        -HashAlgorithm SHA256 `
        -NotAfter $NotAfter
}
