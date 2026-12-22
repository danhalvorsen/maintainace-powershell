# Entra ID features

This is the public script directory for major Entra operations, such as creating,
modifying or deleting an app registration.

- [Create a single-tenant app registration via Bicep](documentation/README-New-EntraAppRegistration.md).
  There is no separate modify or delete entry point yet.

Each operation should compose internal functions and locate any templates it
needs in the [Entra Bicep catalog](../../templates/bicep/azure-entra-id/).
Helper functions and example checks are not public feature entry points.
