# Microsoft Graph fragments

Import the internal Fragment module and call a named function directly. These functions use an existing Graph Global session for the explicit tenant. The [request executor](documentation/README-Invoke-GraphRequest.md) owns paging, checkpoint validation and mutation confirmation. No fragment signs in or grants consent.

## Users

- [Get-GraphCurrentUser](Users/documentation/README-Get-GraphCurrentUser.md)
- [Get-GraphUserList](Users/documentation/README-Get-GraphUserList.md)
- [Get-GraphUser](Users/documentation/README-Get-GraphUser.md)
- [New-GraphUser](Users/documentation/README-New-GraphUser.md)
- [Update-GraphUser](Users/documentation/README-Update-GraphUser.md)
- [Remove-GraphUser](Users/documentation/README-Remove-GraphUser.md)
- [Get-GraphUserManager](Users/documentation/README-Get-GraphUserManager.md)
- [Get-GraphUserDirectReports](Users/documentation/README-Get-GraphUserDirectReports.md)
- [Get-GraphUserMemberships](Users/documentation/README-Get-GraphUserMemberships.md)
- [Get-GraphUserTransitiveMemberships](Users/documentation/README-Get-GraphUserTransitiveMemberships.md)
- [Get-GraphUserAuthenticationMethods](Users/documentation/README-Get-GraphUserAuthenticationMethods.md)
- [Get-GraphUserDelta](Users/documentation/README-Get-GraphUserDelta.md)

## Groups

- [Get-GraphGroupList](Groups/documentation/README-Get-GraphGroupList.md)
- [Get-GraphGroup](Groups/documentation/README-Get-GraphGroup.md)
- [New-GraphGroup](Groups/documentation/README-New-GraphGroup.md)
- [Update-GraphGroup](Groups/documentation/README-Update-GraphGroup.md)
- [Remove-GraphGroup](Groups/documentation/README-Remove-GraphGroup.md)
- [Get-GraphGroupMembers](Groups/documentation/README-Get-GraphGroupMembers.md)
- [Get-GraphGroupTransitiveMembers](Groups/documentation/README-Get-GraphGroupTransitiveMembers.md)
- [Add-GraphGroupMember](Groups/documentation/README-Add-GraphGroupMember.md)
- [Remove-GraphGroupMember](Groups/documentation/README-Remove-GraphGroupMember.md)
- [Get-GraphGroupOwners](Groups/documentation/README-Get-GraphGroupOwners.md)
- [Get-GraphGroupDelta](Groups/documentation/README-Get-GraphGroupDelta.md)

## Applications

- [Get-GraphApplicationList](Applications/documentation/README-Get-GraphApplicationList.md)
- [Get-GraphApplication](Applications/documentation/README-Get-GraphApplication.md)
- [New-GraphApplication](Applications/documentation/README-New-GraphApplication.md)
- [Update-GraphApplication](Applications/documentation/README-Update-GraphApplication.md)
- [Get-GraphServicePrincipalList](Applications/documentation/README-Get-GraphServicePrincipalList.md)
- [Get-GraphServicePrincipal](Applications/documentation/README-Get-GraphServicePrincipal.md)
- [Get-GraphServicePrincipalAppRoleAssignments](Applications/documentation/README-Get-GraphServicePrincipalAppRoleAssignments.md)
- [Get-GraphServicePrincipalOauth2PermissionGrants](Applications/documentation/README-Get-GraphServicePrincipalOauth2PermissionGrants.md)
- [Get-GraphApplicationOwners](Applications/documentation/README-Get-GraphApplicationOwners.md)

## Security

- [Get-GraphSignIns](Security/documentation/README-Get-GraphSignIns.md)
- [Get-GraphDirectoryAudits](Security/documentation/README-Get-GraphDirectoryAudits.md)
- [Get-GraphConditionalAccessPolicies](Security/documentation/README-Get-GraphConditionalAccessPolicies.md)
- [Get-GraphNamedLocations](Security/documentation/README-Get-GraphNamedLocations.md)
- [Get-GraphRiskyUsers](Security/documentation/README-Get-GraphRiskyUsers.md)
- [Get-GraphRiskDetections](Security/documentation/README-Get-GraphRiskDetections.md)
- [Get-GraphAuthenticationMethodsPolicy](Security/documentation/README-Get-GraphAuthenticationMethodsPolicy.md)
- [Get-GraphAuthorizationPolicy](Security/documentation/README-Get-GraphAuthorizationPolicy.md)

## Roles

- [Get-GraphRoleDefinitions](Roles/documentation/README-Get-GraphRoleDefinitions.md)
- [Get-GraphRoleAssignments](Roles/documentation/README-Get-GraphRoleAssignments.md)
- [Get-GraphDirectoryRoles](Roles/documentation/README-Get-GraphDirectoryRoles.md)
- [Get-GraphDirectoryRoleMembers](Roles/documentation/README-Get-GraphDirectoryRoleMembers.md)
- [Get-GraphRoleAssignmentScheduleInstances](Roles/documentation/README-Get-GraphRoleAssignmentScheduleInstances.md)

## Devices

- [Get-GraphDeviceList](Devices/documentation/README-Get-GraphDeviceList.md)
- [Get-GraphDevice](Devices/documentation/README-Get-GraphDevice.md)
- [Update-GraphDevice](Devices/documentation/README-Update-GraphDevice.md)
- [Remove-GraphDevice](Devices/documentation/README-Remove-GraphDevice.md)
- [Get-GraphManagedDevices](Devices/documentation/README-Get-GraphManagedDevices.md)
- [Get-GraphDeviceCompliancePolicies](Devices/documentation/README-Get-GraphDeviceCompliancePolicies.md)
