@{
    # Users
    GetMe = @{ Method='GET'; Path='/me'; Result='Object' }
    ListUsers = @{ Method='GET'; Path='/users'; Result='List' }
    GetUser = @{ Method='GET'; Path='/users/{UserId}'; Result='Object' }
    CreateUser = @{ Method='POST'; Path='/users'; Body='Object'; Result='Object' }
    UpdateUser = @{ Method='PATCH'; Path='/users/{UserId}'; Body='Object'; Result='None' }
    DeleteUser = @{ Method='DELETE'; Path='/users/{UserId}'; Result='None' }
    GetUserManager = @{ Method='GET'; Path='/users/{UserId}/manager'; Result='Object' }
    ListUserDirectReports = @{ Method='GET'; Path='/users/{UserId}/directReports'; Result='List' }
    ListUserMemberships = @{ Method='GET'; Path='/users/{UserId}/memberOf'; Result='List' }
    ListUserTransitiveMemberships = @{ Method='GET'; Path='/users/{UserId}/transitiveMemberOf'; Result='List' }
    ListUserAuthenticationMethods = @{ Method='GET'; Path='/users/{UserId}/authentication/methods'; Result='List' }
    GetUsersDelta = @{ Method='GET'; Path='/users/delta'; Result='Delta' }

    # Groups
    ListGroups = @{ Method='GET'; Path='/groups'; Result='List' }
    GetGroup = @{ Method='GET'; Path='/groups/{GroupId}'; Result='Object' }
    CreateGroup = @{ Method='POST'; Path='/groups'; Body='Object'; Result='Object' }
    UpdateGroup = @{ Method='PATCH'; Path='/groups/{GroupId}'; Body='Object'; Result='None' }
    DeleteGroup = @{ Method='DELETE'; Path='/groups/{GroupId}'; Result='None' }
    ListGroupMembers = @{ Method='GET'; Path='/groups/{GroupId}/members'; Result='List' }
    ListGroupTransitiveMembers = @{ Method='GET'; Path='/groups/{GroupId}/transitiveMembers'; Result='List' }
    AddGroupMember = @{ Method='POST'; Path='/groups/{GroupId}/members/$ref'; Body='MemberReference'; Result='None' }
    RemoveGroupMember = @{ Method='DELETE'; Path='/groups/{GroupId}/members/{MemberId}/$ref'; Result='None' }
    ListGroupOwners = @{ Method='GET'; Path='/groups/{GroupId}/owners'; Result='List' }
    GetGroupsDelta = @{ Method='GET'; Path='/groups/delta'; Result='Delta' }

    # Applications and service principals
    ListApplications = @{ Method='GET'; Path='/applications'; Result='List' }
    GetApplication = @{ Method='GET'; Path='/applications/{ApplicationObjectId}'; Result='Object' }
    CreateApplication = @{ Method='POST'; Path='/applications'; Body='Object'; Result='Object' }
    UpdateApplication = @{ Method='PATCH'; Path='/applications/{ApplicationObjectId}'; Body='Object'; Result='None' }
    ListServicePrincipals = @{ Method='GET'; Path='/servicePrincipals'; Result='List' }
    GetServicePrincipal = @{ Method='GET'; Path='/servicePrincipals/{ServicePrincipalId}'; Result='Object' }
    ListServicePrincipalAppRoleAssignments = @{ Method='GET'; Path='/servicePrincipals/{ServicePrincipalId}/appRoleAssignments'; Result='List' }
    ListServicePrincipalOauth2PermissionGrants = @{ Method='GET'; Path='/servicePrincipals/{ServicePrincipalId}/oauth2PermissionGrants'; Result='List' }
    ListApplicationOwners = @{ Method='GET'; Path='/applications/{ApplicationObjectId}/owners'; Result='List' }

    # Identity and security
    ListSignIns = @{ Method='GET'; Path='/auditLogs/signIns'; Result='List' }
    ListDirectoryAudits = @{ Method='GET'; Path='/auditLogs/directoryAudits'; Result='List' }
    ListConditionalAccessPolicies = @{ Method='GET'; Path='/identity/conditionalAccess/policies'; Result='List' }
    ListNamedLocations = @{ Method='GET'; Path='/identity/conditionalAccess/namedLocations'; Result='List' }
    ListRiskyUsers = @{ Method='GET'; Path='/identityProtection/riskyUsers'; Result='List' }
    ListRiskDetections = @{ Method='GET'; Path='/identityProtection/riskDetections'; Result='List' }
    GetAuthenticationMethodsPolicy = @{ Method='GET'; Path='/policies/authenticationMethodsPolicy'; Result='Object' }
    GetAuthorizationPolicy = @{ Method='GET'; Path='/policies/authorizationPolicy'; Result='Object' }

    # Roles and permissions
    ListRoleDefinitions = @{ Method='GET'; Path='/roleManagement/directory/roleDefinitions'; Result='List' }
    ListRoleAssignments = @{ Method='GET'; Path='/roleManagement/directory/roleAssignments'; Result='List' }
    ListDirectoryRoles = @{ Method='GET'; Path='/directoryRoles'; Result='List' }
    ListDirectoryRoleMembers = @{ Method='GET'; Path='/directoryRoles/{DirectoryRoleId}/members'; Result='List' }
    ListRoleAssignmentScheduleInstances = @{ Method='GET'; Path='/roleManagement/directory/roleAssignmentScheduleInstances'; Result='List' }

    # Devices
    ListDevices = @{ Method='GET'; Path='/devices'; Result='List' }
    GetDevice = @{ Method='GET'; Path='/devices/{DeviceObjectId}'; Result='Object' }
    UpdateDevice = @{ Method='PATCH'; Path='/devices/{DeviceObjectId}'; Body='Object'; Result='None' }
    DeleteDevice = @{ Method='DELETE'; Path='/devices/{DeviceObjectId}'; Result='None' }
    ListManagedDevices = @{ Method='GET'; Path='/deviceManagement/managedDevices'; Result='List' }
    ListDeviceCompliancePolicies = @{ Method='GET'; Path='/deviceManagement/deviceCompliancePolicies'; Result='List' }
}
