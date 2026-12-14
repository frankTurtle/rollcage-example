using './main.bicep'

param appName = 'rcexample'
param ciPrincipalId = '00000000-0000-0000-0000-000000000000' // replace with the pipeline identity's object ID
param tags = {
  app: 'rollcage-example'
  managedBy: 'bicep'
}
