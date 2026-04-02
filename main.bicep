// ============================================================
// main.bicep — Subscription-scoped root module
// Deploys: Resource Group → Log Analytics + DCR → App Service (Blazor)
//
// Deploy with:
//   az deployment sub create \
//     --location westeurope \
//     --template-file main.bicep \
//     --parameters environmentName=dev location=westeurope
//
// NOTE: Illustrative sample. Production deployment uses azd (Azure Developer CLI),
//       additional modules for Cosmos DB, SignalR, and Automation Account, plus
//       post-deploy scripts to configure managed identity permissions and DCR
//       associations on AVD session hosts.
// ============================================================

targetScope = 'subscription'

@description('Environment name used for resource naming (e.g. dev, prod)')
param environmentName string

@description('Primary Azure region for all resources')
param location string

@description('Azure AD application (client) ID for web app authentication')
param aadClientId string = '<your-aad-client-id>'

@description('Azure AD tenant ID')
param aadTenantId string = '<your-aad-tenant-id>'

// ── Naming ────────────────────────────────────────────────────────────────────
var resourceToken = toLower(uniqueString(subscription().id, environmentName, location))
var tags = {
  environment: environmentName
  managedBy: 'bicep'
}

// ── Resource Group ────────────────────────────────────────────────────────────
resource rg 'Microsoft.Resources/resourceGroups@2021-04-01' = {
  name: 'rg-${environmentName}-${resourceToken}'
  location: location
  tags: tags
}

// ── Log Analytics + Data Collection Rule ─────────────────────────────────────
module logAnalytics 'log-analytics.bicep' = {
  name: 'log-analytics'
  scope: resourceGroup(rg.name)
  params: {
    location: location
    tags: tags
  }
}

// ── App Service (Blazor Server) ───────────────────────────────────────────────
module webResources 'resources.bicep' = {
  name: 'resources'
  scope: resourceGroup(rg.name)
  params: {
    environmentName: environmentName
    location: location
    resourceToken: resourceToken
    aadClientId: aadClientId
    aadTenantId: aadTenantId
    tags: tags
    logAnalyticsWorkspaceId: logAnalytics.outputs.workspaceId
    dataCollectionRuleId: logAnalytics.outputs.dataCollectionRuleId
  }
}

// ── Outputs (picked up by azd / pipeline) ────────────────────────────────────
output AZURE_LOCATION string = location
output AZURE_TENANT_ID string = aadTenantId
output WEBAPP_NAME string = webResources.outputs.webAppName
output WEBAPP_URL string = webResources.outputs.webAppUrl
output LOG_ANALYTICS_WORKSPACE_ID string = logAnalytics.outputs.workspaceId
output DATA_COLLECTION_RULE_ID string = logAnalytics.outputs.dataCollectionRuleId
