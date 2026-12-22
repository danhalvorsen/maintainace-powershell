targetScope = 'tenant'

@minLength(1)
type nonEmptyString = string

@sealed()
type partnerIdentityProvider = {
  displayName: nonEmptyString
  domainName: nonEmptyString
  issuerUri: nonEmptyString
  passiveSignInUri: nonEmptyString
  metadataExchangeUri: nonEmptyString
  signingCertificate: nonEmptyString
}

param partner partnerIdentityProvider

// A request body for review, not a deployment or a trust relationship.
output federationBody object = {
  '@odata.type': '#microsoft.graph.samlOrWsFedExternalDomainFederation'
  preferredAuthenticationProtocol: 'saml'
  displayName: partner.displayName
  issuerUri: partner.issuerUri
  passiveSignInUri: partner.passiveSignInUri
  metadataExchangeUri: partner.metadataExchangeUri
  signingCertificate: partner.signingCertificate
  domains: [
    {
      '@odata.type': 'microsoft.graph.externalDomainName'
      id: partner.domainName
    }
  ]
}
