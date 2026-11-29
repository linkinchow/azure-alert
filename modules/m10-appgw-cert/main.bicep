// M10 App Gateway certificate expiry: listener (SSL) certificates, trusted root certificates (backend TLS) and trusted
// client certificates (mTLS) uploaded to Application Gateways, parsed from ARG. Only certificates in use are checked.
// Stages: Notice (within noticeDays), Urgent (within urgentDays), Expired (reminded once a month until replaced).
// This checks current state rather than event history, so the first run reports at once (no bootstrap silence).
targetScope = 'resourceGroup'

param prefix string
param location string = resourceGroup().location
param tags object = {}
param identityId string
param routerName string
param actionGroupId string = ''
param argScope object = {}
param excludedSubscriptionIds array = []
param deployedAt string = utcNow('yyyy-MM-ddTHH:mm:ssZ')
param enabled bool = true

@description('First reminder: days before expiry.')
param noticeDays int = 30

@description('Second reminder: days before expiry.')
param urgentDays int = 7

var query = replace(replace(loadTextContent('query.kql'), '__NOTICE_DAYS__', string(noticeDays)), '__URGENT_DAYS__', string(urgentDays))

module pull '../shared/pull-module.bicep' = {
  name: '${prefix}-m10-appgw-cert'
  params: {
    name: '${prefix}-m10-appgw-cert'
    location: location
    tags: tags
    moduleName: 'm10-appgw-cert'
    query: query
    identityId: identityId
    routerName: routerName
    actionGroupId: actionGroupId
    argScope: argScope
    excludedSubscriptionIds: excludedSubscriptionIds
    bootstrapSilent: false
    deployedAt: deployedAt
    intervalMinutes: 360
    // fingerprints (stage, and month for expired certificates) must outlive the longest stage
    retentionHours: 1000
    enabled: enabled
  }
}

output workflowName string = pull.outputs.workflowName
