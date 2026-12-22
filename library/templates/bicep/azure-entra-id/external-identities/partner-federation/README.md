# Inbound partner federation: SAML

Partner employees authenticate at their own identity provider (IdP). Your Entra
tenant is the relying party. This example produces a **proposed Microsoft Graph
request body** for one partner domain. It creates no resources, sends no request,
and does not invite users, grant application access or create an app registration.

## Try it locally

From this directory with the standalone Bicep CLI:

```powershell
bicep build .\inbound-saml.bicep --stdout
bicep build-params .\example.bicepparam --stdout
bicep snapshot .\example.bicepparam --mode validate
```

The [template](inbound-saml.bicep) owns the sealed input contract and fixes the
protocol to SAML. The [example](example.bicepparam) supplies fictitious partner
data. Try omitting `issuerUri` from a copy of the example: `build-params` should
reject it. Compilation checks the shape, not whether the IdP is trustworthy,
reachable or correctly configured. No Azure login is needed.
The snapshot command (tested with Bicep 0.50.24) compares the evaluated body
and empty resource list with the [expected result](example.snapshot.json).

## Before any real trust setup

Obtain the partner's issuer, sign-in endpoint, metadata and **public** signing
certificate through a verified channel. Graph expects the base64-encoded public
X.509 certificate, not a private key, PFX, or thumbprint. The sample certificate
is deliberately invalid. Verify domain eligibility, required DNS proof, claims,
tenant-specific audience and certificate rollover with the partner. Check for an
existing federation before planning a create or update; executing that plan
requires separate approval.

- [Entra direct federation prerequisites](https://learn.microsoft.com/en-us/entra/external-id/direct-federation)
- [Microsoft Graph federation creation contract](https://learn.microsoft.com/en-us/graph/api/samlorwsfedexternaldomainfederation-post?view=graph-rest-1.0)
