// Azure hosting for the example service: a storage account for build artifacts and signed
// provenance bundles, and a Key Vault that holds the cosign signing key. The CI identity gets
// read access to the artifacts only. Rollcage piece 06 checks this file on every pull request
// (rules PG007-PG009); `az deployment group create -f infra/azure/main.bicep -p infra/azure/main.bicepparam`
// deploys it.
targetScope = 'resourceGroup'

@description('Short name used in every resource name.')
@minLength(3)
@maxLength(11)
param appName string

param location string = resourceGroup().location

@description('Object ID of the pipeline identity that reads artifacts.')
param ciPrincipalId string

@description('Tags applied to every resource.')
param tags object = {}

module artifacts 'modules/artifact-storage.bicep' = {
  name: 'artifacts'
  params: {
    name: '${appName}art${uniqueString(resourceGroup().id)}'
    location: location
    readerPrincipalId: ciPrincipalId
    tags: tags
  }
}

module signingVault 'modules/signing-vault.bicep' = {
  name: 'signing-vault'
  params: {
    name: '${appName}-kv-${uniqueString(resourceGroup().id)}'
    location: location
    tags: tags
  }
}

output artifactContainerUrl string = artifacts.outputs.containerUrl
output vaultUri string = signingVault.outputs.vaultUri
