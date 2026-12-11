using './main.bicep'

param location = 'switzerlandnorth'
param appName = 'ci-cd-antigravity'
param environmentName = 'prod'
param imageRepository = 'ci-cd-antigravity'
param imageTag = 'initial'
param deployContainerApp = true
