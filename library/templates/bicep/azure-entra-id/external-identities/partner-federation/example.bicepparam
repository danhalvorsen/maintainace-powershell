using './inbound-saml.bicep'

param partner = {
  displayName: 'Example Partner SAML IdP'
  domainName: 'partner.example'
  issuerUri: 'https://idp.partner.example/saml'
  passiveSignInUri: 'https://idp.partner.example/sso'
  metadataExchangeUri: 'https://idp.partner.example/metadata'
  signingCertificate: 'NOT-A-CERTIFICATE-OFFLINE-EXAMPLE-ONLY'
}
