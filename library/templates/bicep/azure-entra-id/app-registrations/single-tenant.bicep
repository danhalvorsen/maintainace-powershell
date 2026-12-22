targetScope = 'subscription'
extension microsoftGraphV1

@minLength(1)
param displayName string

@minLength(1)
param uniqueName string

resource application 'Microsoft.Graph/applications@v1.0' = {
  uniqueName: uniqueName
  displayName: displayName
  signInAudience: 'AzureADMyOrg'
}

output applicationObjectId string = application.id
output clientId string = application.appId
