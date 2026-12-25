#!/usr/bin/env bash
# Cloudadapt setup for Google Cloud, version 1.0.0
#
# Makes, in your own Google Cloud: one small project, an identity pool in it that trusts one
# Cloudadapt connection and nothing else, and read-only roles that name every permission. No key,
# no service account. It asks Google for no token and prints none. To Cloudadapt it sends the code of your command (--ask), to ask whose it is, and nothing about your Google Cloud.
# What it makes is shown first, and nothing is made before you type yes.
#
#   bash cloudadapt-gcp.sh --connection <id> ...      set up, or repair; may run any number of times
#   bash cloudadapt-gcp.sh --explain                  every permission, and what it could bring back
#   bash cloudadapt-gcp.sh --print  --connection <id> what stands at Google now
#   bash cloudadapt-gcp.sh --stop   --connection <id> switch the access off at once (--start: on again)
#   bash cloudadapt-gcp.sh --remove --connection <id> take everything away again
#
# Needs gcloud, bq, curl and jq, as Google's Cloud Shell has them.
set -uo pipefail
umask 077
export CLOUDSDK_CORE_DISABLE_PROMPTS=1 CLOUDSDK_SURVEY_DISABLE_PROMPTS=1

VERSION='1.0.0'
PACKS='core bill prices usage bigquery recommender'
MOST_PLACES=50
MOST_ROLES=300
PROVIDER=cloudadapt
SERVICES_FIRST='iam.googleapis.com sts.googleapis.com cloudasset.googleapis.com cloudresourcemanager.googleapis.com serviceusage.googleapis.com cloudbilling.googleapis.com'
SERVICES_MORE='recommender.googleapis.com bigquery.googleapis.com sqladmin.googleapis.com pubsub.googleapis.com cloudcommerceconsumerprocurement.googleapis.com kmsinventory.googleapis.com'
SERVICE_FIGURES=monitoring.googleapis.com # works without a billing account, and then says itself that one is missing
SERVICES_USAGE='spanner.googleapis.com dataflow.googleapis.com bigtableadmin.googleapis.com'
# What Google switches on beside those, and what a new project holds by itself (read 2026-12-24).
SERVICES_ALONG='analyticshub.googleapis.com backupdr.googleapis.com bigqueryconnection.googleapis.com bigquerydatapolicy.googleapis.com bigquerydatatransfer.googleapis.com bigquerymigration.googleapis.com bigqueryreservation.googleapis.com bigquerystorage.googleapis.com compute.googleapis.com dataform.googleapis.com dataplex.googleapis.com deploymentmanager.googleapis.com iamcredentials.googleapis.com logging.googleapis.com oslogin.googleapis.com servicenetworking.googleapis.com storage-api.googleapis.com storage-component.googleapis.com telemetry.googleapis.com'
KINDS_ALONG='cloudresourcemanager.googleapis.com/Project iam.googleapis.com/Role iam.googleapis.com/WorkloadIdentityPool iam.googleapis.com/WorkloadIdentityPoolProvider serviceusage.googleapis.com/Service cloudbilling.googleapis.com/ProjectBillingInfo compute.googleapis.com/Project bigquery.googleapis.com/Dataset bigquery.googleapis.com/Table'

# Every permission, by role. An organization's role holds three more than a project's: Google keeps
# those for organizations and folders.
title() {
  case $1 in
    cloudadaptCore) printf '%s' 'Cloudadapt: resources' ;;
    cloudadaptBill) printf '%s' 'Cloudadapt: billing account' ;;
    cloudadaptBillRows) printf '%s' 'Cloudadapt: billing export' ;;
    cloudadaptPrices) printf '%s' 'Cloudadapt: orders' ;;
    cloudadaptUsage) printf '%s' 'Cloudadapt: usage metrics' ;;
    cloudadaptBigquery) printf '%s' 'Cloudadapt: BigQuery sizes' ;;
    cloudadaptRecommender) printf '%s' 'Cloudadapt: recommendations by Google' ;;
    cloudadaptQuota) printf '%s' 'Cloudadapt: quota' ;;
    cloudadaptJobs) printf '%s' 'Cloudadapt: queries' ;;
  esac
}
permissions() { # <role> <o or p>
  if [ "$2" = o ]; then held "$1"; else held "$1" | grep -vxE 'resourcemanager[.]folders[.]get|resourcemanager[.]folders[.]list|resourcemanager[.]projects[.]list'; fi
}
held() {
  case $1 in
    cloudadaptCore) cat <<'LIST' ;;
aiplatform.deploymentResourcePools.list
aiplatform.endpoints.get
aiplatform.featureOnlineStores.list
aiplatform.featurestores.list
aiplatform.indexEndpoints.list
aiplatform.persistentResources.list
alloydb.clusters.get
alloydb.clusters.list
alloydb.instances.get
alloydb.instances.list
apigee.environments.get
apigee.environments.list
apigee.instanceattachments.list
apigee.instances.list
apigee.organizations.get
artifactregistry.repositories.get
bigquery.bireservations.get
bigquery.capacityCommitments.get
bigquery.capacityCommitments.list
bigquery.reservationAssignments.list
bigquery.reservations.get
bigquery.reservations.list
bigtable.clusters.get
bigtable.instances.get
cloudasset.assets.listAiplatformCustomJobs
cloudasset.assets.listAiplatformEndpoints
cloudasset.assets.listAiplatformModels
cloudasset.assets.listAppengineApplications
cloudasset.assets.listAppengineServices
cloudasset.assets.listAppengineVersions
cloudasset.assets.listArtifactregistryRepositories
cloudasset.assets.listBigqueryDatasets
cloudasset.assets.listBigqueryTables
cloudasset.assets.listBigtableAppProfile
cloudasset.assets.listBigtableBackup
cloudasset.assets.listBigtableCluster
cloudasset.assets.listBigtableInstance
cloudasset.assets.listBigtableTable
cloudasset.assets.listCloudDocumentAIProcessorVersion
cloudasset.assets.listCloudbillingProjectBillingInfos
cloudasset.assets.listCloudfunctionsFunctions
cloudasset.assets.listCloudfunctionsGen2Functions
cloudasset.assets.listCloudkmsCryptoKeyVersions
cloudasset.assets.listCloudkmsCryptoKeys
cloudasset.assets.listCloudkmsKeyRings
cloudasset.assets.listCloudmemcacheInstances
cloudasset.assets.listCloudresourcemanagerFolders
cloudasset.assets.listCloudresourcemanagerOrganizations
cloudasset.assets.listCloudresourcemanagerProjects
cloudasset.assets.listCloudresourcemanagerTagBindings
cloudasset.assets.listCloudresourcemanagerTagKeys
cloudasset.assets.listCloudresourcemanagerTagValues
cloudasset.assets.listComposerEnvironments
cloudasset.assets.listComputeAddress
cloudasset.assets.listComputeAutoscalers
cloudasset.assets.listComputeBackendBuckets
cloudasset.assets.listComputeBackendServices
cloudasset.assets.listComputeCommitments
cloudasset.assets.listComputeDisks
cloudasset.assets.listComputeForwardingRules
cloudasset.assets.listComputeGlobalAddress
cloudasset.assets.listComputeGlobalForwardingRules
cloudasset.assets.listComputeImages
cloudasset.assets.listComputeInstanceGroupManagers
cloudasset.assets.listComputeInstanceGroups
cloudasset.assets.listComputeInstanceTemplates
cloudasset.assets.listComputeInstances
cloudasset.assets.listComputeInterconnect
cloudasset.assets.listComputeInterconnectAttachment
cloudasset.assets.listComputeNetworkEndpointGroups
cloudasset.assets.listComputeNetworks
cloudasset.assets.listComputeNodeGroups
cloudasset.assets.listComputeNodeTemplates
cloudasset.assets.listComputePacketMirrorings
cloudasset.assets.listComputeRegionAutoscaler
cloudasset.assets.listComputeRegionBackendServices
cloudasset.assets.listComputeRegionDisk
cloudasset.assets.listComputeRegionInstanceGroup
cloudasset.assets.listComputeRegionInstanceGroupManager
cloudasset.assets.listComputeReservations
cloudasset.assets.listComputeResourcePolicies
cloudasset.assets.listComputeRouters
cloudasset.assets.listComputeServiceAttachments
cloudasset.assets.listComputeSnapshots
cloudasset.assets.listComputeSubnetworks
cloudasset.assets.listComputeTargetHttpProxies
cloudasset.assets.listComputeTargetHttpsProxies
cloudasset.assets.listComputeTargetInstances
cloudasset.assets.listComputeTargetPools
cloudasset.assets.listComputeTargetSslProxies
cloudasset.assets.listComputeTargetTcpProxies
cloudasset.assets.listComputeTargetVpnGateways
cloudasset.assets.listComputeUrlMaps
cloudasset.assets.listComputeVpnGateways
cloudasset.assets.listComputeVpnTunnels
cloudasset.assets.listConnectorsConnections
cloudasset.assets.listContainerClusters
cloudasset.assets.listContainerNodepool
cloudasset.assets.listDataflowJobs
cloudasset.assets.listDatafusionInstance
cloudasset.assets.listDataprocClusters
cloudasset.assets.listFileBackups
cloudasset.assets.listFileInstances
cloudasset.assets.listFirestoreDatabases
cloudasset.assets.listIdsEndpoints
cloudasset.assets.listMetastoreServices
cloudasset.assets.listPubsubSnapshots
cloudasset.assets.listPubsubSubscriptions
cloudasset.assets.listPubsubTopics
cloudasset.assets.listRedisInstances
cloudasset.assets.listRunRevision
cloudasset.assets.listRunService
cloudasset.assets.listSecretManagerSecretVersions
cloudasset.assets.listSecretManagerSecrets
cloudasset.assets.listServiceusageServices
cloudasset.assets.listSpannerBackups
cloudasset.assets.listSpannerDatabases
cloudasset.assets.listSpannerInstances
cloudasset.assets.listSqladminBackupRuns
cloudasset.assets.listSqladminInstances
cloudasset.assets.listStorageBuckets
cloudasset.assets.listTpuNodes
cloudasset.assets.listVpcaccessConnector
cloudkms.cryptoKeys.get
cloudkms.protectedResources.search
cloudsql.backupRuns.list
cloudsql.instances.get
cloudsql.instances.getDiskShrinkConfig
cloudsql.instances.list
compute.addresses.get
compute.addresses.list
compute.autoscalers.get
compute.backendServices.get
compute.backendServices.list
compute.commitments.get
compute.disks.get
compute.disks.list
compute.forwardingRules.get
compute.forwardingRules.list
compute.futureReservations.list
compute.globalAddresses.get
compute.globalAddresses.list
compute.globalForwardingRules.get
compute.globalForwardingRules.list
compute.images.get
compute.instanceGroupManagers.get
compute.instanceGroupManagers.list
compute.instanceGroups.get
compute.instances.get
compute.instances.list
compute.instantSnapshots.list
compute.machineImages.list
compute.machineTypes.list
compute.networkEndpointGroups.get
compute.nodeGroups.get
compute.nodeTemplates.get
compute.regionBackendServices.get
compute.reservations.get
compute.routers.get
compute.snapshots.get
compute.snapshots.list
compute.storagePools.list
compute.targetGrpcProxies.list
compute.vpnGateways.get
compute.vpnTunnels.get
container.clusters.get
container.clusters.list
dataflow.jobs.get
dataproc.clusters.get
datastore.databases.getMetadata
file.instances.get
lustre.instances.list
managedkafka.clusters.list
memcache.instances.get
memorystore.instances.get
memorystore.instances.list
netapp.storagePools.list
networksecurity.firewallEndpointAssociations.list
networksecurity.firewallEndpoints.list
networkservices.gateways.list
notebooks.instances.list
parallelstore.instances.list
pubsub.subscriptions.get
pubsub.subscriptions.list
pubsub.topics.get
pubsub.topics.list
redis.clusters.get
redis.clusters.list
redis.instances.get
resourcemanager.folders.get
resourcemanager.folders.list
resourcemanager.projects.get
resourcemanager.projects.list
run.instances.list
run.jobs.list
run.workerpools.list
spanner.instances.get
storage.buckets.get
storage.buckets.list
workstations.workstationClusters.list
workstations.workstationConfigs.list
workstations.workstations.list
LIST
    cloudadaptBill) cat <<'LIST' ;;
billing.accounts.get
billing.accounts.list
billing.resourceAssociations.list
LIST
    cloudadaptBillRows) cat <<'LIST' ;;
bigquery.datasets.get
bigquery.datasets.getIamPolicy
bigquery.tables.get
bigquery.tables.getData
bigquery.tables.list
LIST
    cloudadaptPrices) cat <<'LIST' ;;
consumerprocurement.orders.list
LIST
    cloudadaptUsage) cat <<'LIST' ;;
monitoring.metricDescriptors.list
monitoring.timeSeries.list
LIST
    cloudadaptBigquery) cat <<'LIST' ;;
bigquery.config.get
bigquery.datasets.get
bigquery.reservations.list
bigquery.tables.get
bigquery.tables.list
LIST
    cloudadaptRecommender) cat <<'LIST' ;;
recommender.bigqueryCapacityCommitmentsRecommendations.list
recommender.bigqueryPartitionClusterRecommendations.list
recommender.bigqueryTableStatsInsights.list
recommender.cloudsqlIdleInstanceRecommendations.list
recommender.cloudsqlOverprovisionedInstanceRecommendations.list
recommender.commitmentUtilizationInsights.list
recommender.computeAddressIdleResourceRecommendations.list
recommender.computeDiskIdleResourceRecommendations.list
recommender.computeIdleResourceRecommendations.list
recommender.computeImageIdleResourceRecommendations.list
recommender.computeInstanceGroupManagerMachineTypeRecommendations.list
recommender.computeInstanceIdleResourceRecommendations.list
recommender.computeInstanceMachineTypeRecommendations.list
recommender.containerDiagnosisRecommendations.list
recommender.locations.list
recommender.resourcemanagerProjectUtilizationRecommendations.list
recommender.runServiceCostRecommendations.list
recommender.usageCommitmentRecommendations.list
LIST
    cloudadaptQuota) cat <<'LIST' ;;
serviceusage.services.use
LIST
    cloudadaptJobs) cat <<'LIST' ;;
bigquery.jobs.create
LIST
  esac
}
explain() {
  cat <<'LIST'
Cloudadapt reads with these roles and no other. None of Google's own roles is used.
What an answer "may carry" is dropped on arrival and never stored, except the rows of your billing export: those are kept, your costs are made from them. Of who may open the export's dataset we keep one fact: whether Google may write to it.

cloudadaptCore, "Cloudadapt: resources"
  aiplatform.deploymentResourcePools.list
  aiplatform.endpoints.get
      may carry: container variables
  aiplatform.featureOnlineStores.list
  aiplatform.featurestores.list
  aiplatform.indexEndpoints.list
  aiplatform.persistentResources.list
  alloydb.clusters.get
  alloydb.clusters.list
  alloydb.instances.get
  alloydb.instances.list
  apigee.environments.get
  apigee.environments.list
  apigee.instanceattachments.list
  apigee.instances.list
  apigee.organizations.get
  artifactregistry.repositories.get
  bigquery.bireservations.get
  bigquery.capacityCommitments.get
  bigquery.capacityCommitments.list
  bigquery.reservationAssignments.list
  bigquery.reservations.get
  bigquery.reservations.list
  bigtable.clusters.get
  bigtable.instances.get
  cloudasset.assets.listAiplatformCustomJobs
      may carry: container variables and arguments
  cloudasset.assets.listAiplatformEndpoints
      may carry: container variables
  cloudasset.assets.listAiplatformModels
      may carry: container variables
  cloudasset.assets.listAppengineApplications
  cloudasset.assets.listAppengineServices
  cloudasset.assets.listAppengineVersions
      may carry: environment variables
  cloudasset.assets.listArtifactregistryRepositories
  cloudasset.assets.listBigqueryDatasets
  cloudasset.assets.listBigqueryTables
      may carry: view text
  cloudasset.assets.listBigtableAppProfile
  cloudasset.assets.listBigtableBackup
  cloudasset.assets.listBigtableCluster
  cloudasset.assets.listBigtableInstance
  cloudasset.assets.listBigtableTable
  cloudasset.assets.listCloudDocumentAIProcessorVersion
  cloudasset.assets.listCloudbillingProjectBillingInfos
  cloudasset.assets.listCloudfunctionsFunctions
      may carry: environment variables
  cloudasset.assets.listCloudfunctionsGen2Functions
      may carry: environment variables
  cloudasset.assets.listCloudkmsCryptoKeyVersions
  cloudasset.assets.listCloudkmsCryptoKeys
  cloudasset.assets.listCloudkmsKeyRings
  cloudasset.assets.listCloudmemcacheInstances
  cloudasset.assets.listCloudresourcemanagerFolders
  cloudasset.assets.listCloudresourcemanagerOrganizations
  cloudasset.assets.listCloudresourcemanagerProjects
  cloudasset.assets.listCloudresourcemanagerTagBindings
  cloudasset.assets.listCloudresourcemanagerTagKeys
  cloudasset.assets.listCloudresourcemanagerTagValues
  cloudasset.assets.listComposerEnvironments
      may carry: environment variables
  cloudasset.assets.listComputeAddress
  cloudasset.assets.listComputeAutoscalers
  cloudasset.assets.listComputeBackendBuckets
  cloudasset.assets.listComputeBackendServices
  cloudasset.assets.listComputeCommitments
  cloudasset.assets.listComputeDisks
  cloudasset.assets.listComputeForwardingRules
  cloudasset.assets.listComputeGlobalAddress
  cloudasset.assets.listComputeGlobalForwardingRules
  cloudasset.assets.listComputeImages
  cloudasset.assets.listComputeInstanceGroupManagers
  cloudasset.assets.listComputeInstanceGroups
  cloudasset.assets.listComputeInstanceTemplates
      may carry: start-up scripts and metadata
  cloudasset.assets.listComputeInstances
      may carry: start-up scripts and metadata
  cloudasset.assets.listComputeInterconnect
  cloudasset.assets.listComputeInterconnectAttachment
  cloudasset.assets.listComputeNetworkEndpointGroups
  cloudasset.assets.listComputeNetworks
  cloudasset.assets.listComputeNodeGroups
  cloudasset.assets.listComputeNodeTemplates
  cloudasset.assets.listComputePacketMirrorings
  cloudasset.assets.listComputeRegionAutoscaler
  cloudasset.assets.listComputeRegionBackendServices
  cloudasset.assets.listComputeRegionDisk
  cloudasset.assets.listComputeRegionInstanceGroup
  cloudasset.assets.listComputeRegionInstanceGroupManager
  cloudasset.assets.listComputeReservations
  cloudasset.assets.listComputeResourcePolicies
  cloudasset.assets.listComputeRouters
  cloudasset.assets.listComputeServiceAttachments
  cloudasset.assets.listComputeSnapshots
  cloudasset.assets.listComputeSubnetworks
  cloudasset.assets.listComputeTargetHttpProxies
  cloudasset.assets.listComputeTargetHttpsProxies
  cloudasset.assets.listComputeTargetInstances
  cloudasset.assets.listComputeTargetPools
  cloudasset.assets.listComputeTargetSslProxies
  cloudasset.assets.listComputeTargetTcpProxies
  cloudasset.assets.listComputeTargetVpnGateways
  cloudasset.assets.listComputeUrlMaps
  cloudasset.assets.listComputeVpnGateways
  cloudasset.assets.listComputeVpnTunnels
  cloudasset.assets.listConnectorsConnections
      may carry: connector configuration
  cloudasset.assets.listContainerClusters
      may carry: node metadata; client key of old clusters
  cloudasset.assets.listContainerNodepool
      may carry: node metadata
  cloudasset.assets.listDataflowJobs
      may carry: job parameters
  cloudasset.assets.listDatafusionInstance
      may carry: options
  cloudasset.assets.listDataprocClusters
      may carry: properties, metadata
  cloudasset.assets.listFileBackups
  cloudasset.assets.listFileInstances
  cloudasset.assets.listFirestoreDatabases
  cloudasset.assets.listIdsEndpoints
  cloudasset.assets.listMetastoreServices
      may carry: configuration overrides
  cloudasset.assets.listPubsubSnapshots
  cloudasset.assets.listPubsubSubscriptions
      may carry: push address
  cloudasset.assets.listPubsubTopics
  cloudasset.assets.listRedisInstances
  cloudasset.assets.listRunRevision
      may carry: environment variables
  cloudasset.assets.listRunService
      may carry: environment variables
  cloudasset.assets.listSecretManagerSecretVersions
  cloudasset.assets.listSecretManagerSecrets
  cloudasset.assets.listServiceusageServices
  cloudasset.assets.listSpannerBackups
  cloudasset.assets.listSpannerDatabases
  cloudasset.assets.listSpannerInstances
  cloudasset.assets.listSqladminBackupRuns
  cloudasset.assets.listSqladminInstances
  cloudasset.assets.listStorageBuckets
  cloudasset.assets.listTpuNodes
  cloudasset.assets.listVpcaccessConnector
  cloudkms.cryptoKeys.get
  cloudkms.protectedResources.search
  cloudsql.backupRuns.list
  cloudsql.instances.get
  cloudsql.instances.getDiskShrinkConfig
  cloudsql.instances.list
  compute.addresses.get
  compute.addresses.list
  compute.autoscalers.get
  compute.backendServices.get
  compute.backendServices.list
  compute.commitments.get
  compute.disks.get
  compute.disks.list
  compute.forwardingRules.get
  compute.forwardingRules.list
  compute.futureReservations.list
  compute.globalAddresses.get
  compute.globalAddresses.list
  compute.globalForwardingRules.get
  compute.globalForwardingRules.list
  compute.images.get
  compute.instanceGroupManagers.get
  compute.instanceGroupManagers.list
  compute.instanceGroups.get
  compute.instances.get
      may carry: start-up scripts and metadata
  compute.instances.list
      may carry: start-up scripts and metadata
  compute.instantSnapshots.list
  compute.machineImages.list
      may carry: start-up scripts and metadata
  compute.machineTypes.list
  compute.networkEndpointGroups.get
  compute.nodeGroups.get
  compute.nodeTemplates.get
  compute.regionBackendServices.get
  compute.reservations.get
  compute.routers.get
  compute.snapshots.get
  compute.snapshots.list
  compute.storagePools.list
  compute.targetGrpcProxies.list
  compute.vpnGateways.get
  compute.vpnTunnels.get
  container.clusters.get
      may carry: node metadata; client key of old clusters
  container.clusters.list
      may carry: node metadata; client key of old clusters
  dataflow.jobs.get
      may carry: job parameters
  dataproc.clusters.get
      may carry: properties, metadata
  datastore.databases.getMetadata
  file.instances.get
  lustre.instances.list
  managedkafka.clusters.list
  memcache.instances.get
  memorystore.instances.get
  memorystore.instances.list
  netapp.storagePools.list
  networksecurity.firewallEndpointAssociations.list
  networksecurity.firewallEndpoints.list
  networkservices.gateways.list
  notebooks.instances.list
      may carry: metadata
  parallelstore.instances.list
  pubsub.subscriptions.get
      may carry: push address
  pubsub.subscriptions.list
      may carry: push address
  pubsub.topics.get
  pubsub.topics.list
  redis.clusters.get
  redis.clusters.list
  redis.instances.get
  resourcemanager.folders.get (organizations and folders only)
  resourcemanager.folders.list (organizations and folders only)
  resourcemanager.projects.get
  resourcemanager.projects.list (organizations and folders only)
  run.instances.list
      may carry: environment variables, container arguments, e-mail address of the creator
  run.jobs.list
      may carry: environment variables, container arguments, e-mail address of the creator
  run.workerpools.list
      may carry: environment variables, container arguments, e-mail address of the creator
  spanner.instances.get
  storage.buckets.get
  storage.buckets.list
  workstations.workstationClusters.list
  workstations.workstationConfigs.list
      may carry: container variables
  workstations.workstations.list

cloudadaptBill, "Cloudadapt: billing account"
  billing.accounts.get
  billing.accounts.list
  billing.resourceAssociations.list

cloudadaptBillRows, "Cloudadapt: billing export"
  bigquery.datasets.get
      may carry: who may open the dataset, unless datasetView=METADATA is asked
  bigquery.datasets.getIamPolicy
      may carry: who may open this one dataset
  bigquery.tables.get
      may carry: the SQL text of views
  bigquery.tables.getData
      may carry: rows of the export dataset only
  bigquery.tables.list

cloudadaptPrices, "Cloudadapt: orders"
  consumerprocurement.orders.list
      may carry: orders of other Marketplace products

cloudadaptUsage, "Cloudadapt: usage metrics"
  monitoring.metricDescriptors.list
  monitoring.timeSeries.list
      may carry: labels of Query Insights metrics: query text, user, client address; command lines of processes (Ops Agent); values cut out of logs (log-based metrics). None of these metrics is asked for

cloudadaptBigquery, "Cloudadapt: BigQuery sizes"
  bigquery.config.get
  bigquery.datasets.get
      may carry: who may open the dataset, unless datasetView=METADATA is asked
  bigquery.reservations.list
  bigquery.tables.get
      may carry: the SQL text of views
  bigquery.tables.list

cloudadaptRecommender, "Cloudadapt: recommendations by Google"
  recommender.bigqueryCapacityCommitmentsRecommendations.list
  recommender.bigqueryPartitionClusterRecommendations.list
  recommender.bigqueryTableStatsInsights.list
  recommender.cloudsqlIdleInstanceRecommendations.list
  recommender.cloudsqlOverprovisionedInstanceRecommendations.list
  recommender.commitmentUtilizationInsights.list
  recommender.computeAddressIdleResourceRecommendations.list
  recommender.computeDiskIdleResourceRecommendations.list
  recommender.computeIdleResourceRecommendations.list
  recommender.computeImageIdleResourceRecommendations.list
  recommender.computeInstanceGroupManagerMachineTypeRecommendations.list
  recommender.computeInstanceIdleResourceRecommendations.list
  recommender.computeInstanceMachineTypeRecommendations.list
  recommender.containerDiagnosisRecommendations.list
  recommender.locations.list
  recommender.resourcemanagerProjectUtilizationRecommendations.list
  recommender.runServiceCostRecommendations.list
  recommender.usageCommitmentRecommendations.list

cloudadaptQuota, "Cloudadapt: quota"
  serviceusage.services.use

cloudadaptJobs, "Cloudadapt: queries"
  bigquery.jobs.create
LIST
}

{ # Bash reads up to the last line of this block before it runs any of it: a file cut short, or
  # written again by a second copy of the command, never runs by halves.

# ── Words ──────────────────────────────────────────────────────────────────────────────────────
say() { printf '%s\n' "$*"; }
row() { # <number> <name> <text>
  local dots='.....................'
  printf '[%s/5] %s %s %s\n' "$1" "$2" "${dots:${#2}}" "$3"
}
end() { # <exit code> <text>: the last word
  say '' >&2
  say "$2" >&2
  exit "$1"
}
wide() { # <name> <text>: broken into lines under the text
  say "$2" | fold -s -w 78 | awk -v n="$1" '{ printf "%-18s%s\n", (NR == 1 ? n : ""), $0 }'
}
left_out() { say "      $*"; : >"$T/left"; }
changed() { : >"$T/changed"; }
plain() { tr -d '\000-\010\013-\037\177'; } # a name from Google or from us never moves the cursor
sha256() { printf '%s' "$1" | { sha256sum 2>/dev/null || shasum -a 256; } | cut -c1-64; }
plain_ids() { # an old project id with a domain, example.com:shop, is left out, and said
  awk -v f="$T/domains" '/:/ { print >>f; next } { print }'
}
yes_or_no() { # <question>
  local a=''
  [ -n "$YES" ] && return 0
  read -r -p "$1 [yes/no] " a || true
  [ "$a" = yes ] || [ "$a" = y ]
}
pick() { # <question> <file of "value<tab>words">: the chosen value in PICKED; the only one is not asked
  local n i=0 a='' words
  n=$(grep -c . "$2")
  PICKED=''
  if [ "$n" -eq 1 ]; then
    PICKED=$(cut -f1 "$2")
    return 0
  fi
  [ -n "$YES" ] && return 1
  while IFS=$'\t' read -r _ words; do
    i=$((i + 1))
    say "  $i  $words"
  done <"$2"
  read -r -p "$1 [1-$n] " a || true
  case $a in '' | *[!0-9]*) return 1 ;; esac
  [ "$a" -ge 1 ] && [ "$a" -le "$n" ] || return 1
  PICKED=$(sed -n "${a}p" "$2" | cut -f1)
}

# ── Google ─────────────────────────────────────────────────────────────────────────────────────
# What passes by itself: a limit, two changes at once, or something made a second ago.
PASSING='RATE_LIMIT_EXCEEDED|RESOURCE_EXHAUSTED|concurrent policy changes|ABORTED|UNAVAILABLE|status: 50[0-9]|Internal error|Identity Pool does not exist|[Rr]ole.*(does not exist|not found)|timed out|Connection (reset|aborted)'
# A service that was just switched on. Believed only once we make things: before that, off is off.
NOT_ON=''
# For about a minute Google refuses even the person who made a project (63 seconds on 2026-12-24).
# FRESH holds those words while something is asked of such a project, or a grant names its pool;
# everywhere else they are final. PATIENCE is how many seconds they are not believed; SURE_AT, once
# set, is the second of this run from which they are, however many things are asked.
FRESH='' PATIENCE=180 POOL_AT='' SURE_AT='' WAITS=''
NOT_YET='PERMISSION_DENIED|does not have permission|Permission .* denied'
NOT_CARRIED='USER_PROJECT_DENIED|required permission to use project'
try() { # <name> <command...>: its answer in $T/<name>.out, its last refusal in $T/<name>.err
  local n=$1 i=0 until=$((SECONDS + PATIENCE)) a rest
  shift
  [ -z "$SURE_AT" ] || until=$SURE_AT
  while :; do
    "$@" >"$T/$n.out" 2>"$T/$n.err" </dev/null && return 0
    [ "$1" = bq ] && cat "$T/$n.out" >>"$T/$n.err" # bq writes its refusals to its answer
    # The billing service can refuse a new project as the one that carries a call, still after five
    # minutes (2026-12-25), and says nothing of the call itself: asked at once without that project.
    if grep -qE "$NOT_CARRIED" "$T/$n.err" && [[ " $*" == *' --billing-project='* ]]; then
      rest=()
      for a in "$@"; do [[ $a == --billing-project=* ]] || rest+=("$a"); done
      set -- "${rest[@]}"
      continue
    fi
    if [ -n "$FRESH" ] && grep -qE "$FRESH" "$T/$n.err"; then
      [ "$SECONDS" -lt "$until" ] || return 1
      [ -z "$WAITS" ] || ! mkdir "$T/waits" 2>/dev/null || say "$WAITS"
      sleep 2
      continue
    fi
    i=$((i + 1))
    [ "$i" -lt 6 ] && grep -qE "$PASSING$NOT_ON" "$T/$n.err" || return 1
    sleep "$i"
  done
}
out() { cat "$T/$1.out" 2>/dev/null; }
# A clear answer: not there, not yours, or not switched on. Anything else is "not known", and with
# anything not known nothing is deleted and "off" is not said.
answered() { refused_for "$1" "$NOT_YET|NOT_FOUND|[Nn]ot found|$SERVICE_OFF"; }
SERVICE_OFF='SERVICE_DISABLED|has not been used in project|not enabled'
refused_for() { grep -qE "$2" "$T/$1.err" 2>/dev/null; }
# A refusal in words. Never Google's whole text: it names accounts and numbers.
why() { # <name>
  if refused_for "$1" 'workloadIdentityPoolProviders'; then
    say "Your organization allows sign-in only from listed addresses. Add $ISSUER to the rule iam.workloadIdentityPoolProviders."
  elif refused_for "$1" 'allowedPolicyMember|permitted customer'; then
    say "A rule of your organization lists who may get access. Add this one pool: $(pool_name)"
  elif refused_for "$1" 'restrictServiceUsage'; then
    say 'Your organization allows only listed Google services (rule gcp.restrictServiceUsage). Add the ones named by --explain.'
  elif refused_for "$1" 'VPC_SERVICE_CONTROLS|vpcServiceControls'; then
    say "This is inside a service perimeter. Let this identity in with an ingress rule: $(pool_name)"
  elif refused_for "$1" '[Mm]aximum number of (custom )?roles'; then
    say "Google allows $MOST_ROLES custom roles in one organization or project, and they are used up."
  elif refused_for "$1" 'billing quota exceeded'; then
    say 'Your billing account pays for as many projects as Google allows it. Google raises that number on request.'
  elif refused_for "$1" 'UREQ_PROJECT_BILLING|requires billing'; then
    say 'Google asks for a billing account on the setup project.'
  elif refused_for "$1" 'PERMISSION_DENIED|does not have permission|Access Denied|403'; then
    say 'Google says that you may not do this.'
  elif refused_for "$1" 'Precondition check failed'; then
    say 'Somebody else is changing the same thing. Run this command again.'
  elif refused_for "$1" '[A-Z]{3,}(_[A-Z]+)+'; then
    say "Google refused: $(grep -oE '[A-Z]{3,}(_[A-Z]+)+' "$T/$1.err" | head -1)"
  elif ! grep -qi error "$T/$1.err" 2>/dev/null; then
    say 'Google does not show the change yet. Run this command again in a minute.'
  else
    say 'Google did not take it and gave no reason we know. Run this command again.'
  fi
}
slots() { # wait until fewer than <n> run beside this
  while [ "$(jobs -r | grep -c .)" -ge "$1" ]; do sleep 0.2; done
}

# ── The line that goes back to Cloudadapt ──────────────────────────────────────────────────────
check_character() { # Luhn over 36 characters
  local text=${1//[-.]/} alphabet=0123456789abcdefghijklmnopqrstuvwxyz sum=0 double=1 i c before n
  for ((i = ${#text} - 1; i >= 0; i--)); do
    c=${text:$i:1}
    before=${alphabet%%"$c"*}
    n=${#before}
    [ "$double" -eq 1 ] && n=$((n * 2))
    sum=$((sum + n / 36 + n % 36))
    double=$((1 - double))
  done
  printf '%s' "${alphabet:$(((36 - sum % 36) % 36)):1}"
}
the_line() {
  local ids letter body
  case $KIND in
    organization) letter=o ids=$ORG ;;
    folders) letter=f ids=$(cut -d: -f2 <<<"$PLACES" | paste -sd. -) ;;
    projects) letter=p ids=$(cut -d: -f3 <<<"$PLACES" | paste -sd. -) ;;
    bill) letter=b ids=$(tr -d '-' <<<"$BILLING" | tr '[:upper:]' '[:lower:]') ;;
  esac
  # Where the export stands: Cloudadapt looks there, connected or not.
  body="$TAIL-$letter$ids-$NUMBER${EXPORT_HOME:+-x$EXPORT_HOME}"
  printf '%s-%s' "$body" "$(check_character "$body")"
}
pool_name() { printf 'principalSet://iam.googleapis.com/projects/%s/locations/global/workloadIdentityPools/%s/*' "$NUMBER" "$POOL"; }
who() { printf 'principal://iam.googleapis.com/projects/%s/locations/global/workloadIdentityPools/%s/subject/conn:%s:read:%s' "$NUMBER" "$POOL" "$CONNECTION" "$1"; }


# ── Places: o:<number>, f:<number>, p:<id>:<number>, b:<billing account>. Homes: where roles live ──
policy_command() { # <place> <verb>: the command that reads or changes who may do what there
  local id
  id=$(cut -d: -f2 <<<"$1")
  case $1 in
    o:*) CMD=(gcloud organizations "$2" "$id") ;;
    f:*) CMD=(gcloud resource-manager folders "$2" "$id") ;;
    p:*) CMD=(gcloud projects "$2" "$id") ;;
    b:*) CMD=(gcloud billing accounts "$2" "$id" ${QUOTA:+"--billing-project=$QUOTA"}) ;;
  esac
}
key() { case $1 in p:*:*) say "p.$(cut -d: -f2 <<<"$1")" ;; *) tr ':/' '..' <<<"$1" ;; esac; }
named() { # <place>, for a person
  case $1 in
    o:*) printf 'organization %s' "${1#o:}" ;;
    f:*) printf 'folder %s' "${1#f:}" ;;
    p:*) printf 'project %s' "$(cut -d: -f2 <<<"$1")" ;;
    b:*) printf 'billing account %s' "${1#b:}" ;;
  esac
}
read_policy() {
  policy_command "$1" get-iam-policy
  try "policy.$(key "$1")" "${CMD[@]}" --format=json
}
holds() { # <place> <member> <role>
  out "policy.$(key "$1")" | jq -e --arg m "$2" --arg r "$3" \
    'any(.bindings[]?; .role == $r and .condition == null and (.members | index($m) != null))' >/dev/null 2>&1
}
give() { # <place> <member> <role>; the policy was read before
  printf '%s\t%s\t%s\n' "$(word_of "$1")" "$3" "$2" >>"$T/asked"
  holds "$@" && { say "$(named "$1")" >>"$T/given"; return 0; }
  policy_command "$1" add-iam-policy-binding
  case $1 in b:*) ;; *) CMD+=(--condition=None) ;; esac
  try "give.$(key "$1")" "${CMD[@]}" --member="$2" --role="$3" --format=none || return 1
  say "$(named "$1")" >>"$T/given"
  changed
}
is_gone() { # <place>: a project the customer has deleted since holds nothing any more
  [[ $1 == p:* ]] && try n gcloud projects describe "$(cut -d: -f2 <<<"$1")" --format='value(lifecycleState)' && [ "$(out n)" != ACTIVE ]
}
take() { # <place> <member> <role>
  policy_command "$1" remove-iam-policy-binding
  case $1 in b:*) ;; *) CMD+=(--condition=None) ;; esac
  try "take.$(key "$1")" "${CMD[@]}" --member="$2" --role="$3" --format=none || return 1
  changed
}
grants_of() { # <place> <pattern of pool names>: "place<tab>role<tab>member", also after the pool is gone
  out "policy.$(key "$1")" | jq -r --arg place "$1" --arg p "/workloadIdentityPools/($2)/" \
    '.bindings[]? | .role as $r | .members[] | select(test($p)) | "\($place)\t\($r)\t\(.)"'
}
home_of() { case $1 in p:*) cut -d: -f1,2 <<<"$1" ;; *) say "o:$ORG" ;; esac; }
at_home() { case $1 in o:*) say "--organization=${1#o:}" ;; *) say "--project=${1#p:}" ;; esac; }
home_path() { case $1 in o:*) printf 'organizations/%s/roles/' "${1#o:}" ;; *) printf 'projects/%s/roles/' "${1#p:}" ;; esac; }
role_path() { # <home> <role>: its full name, once made
  home_path "$1"
  cat "$T/role.$(key "$1").$2" 2>/dev/null
}

# Every connection has roles of its own: their names end in the connection's. So no other connection,
# and nobody who copied a role of ours, is touched when this one is changed or taken away.
read_roles() { # <home>: ours by name, with whether deleted, title and description; and how many stand in all
  local k
  k=$(key "$1")
  try "all.$k" gcloud iam roles list "$(at_home "$1")" --show-deleted --format='value(name.basename(),deleted,title,description)' || {
    cp "$T/all.$k.err" "$T/roles.$k.err"
    return 1
  }
  out "all.$k" | grep -E "^cloudadapt[A-Za-z]+_$TAIL(_[2-9])?	" >"$T/roles.$k.out"
  out "all.$k" | grep -cE '^[A-Za-z0-9_.]+	(True)?	' >"$T/count.$k"
  return 0
}
make_role() { # <home> <role>: makes it, puts it right, or brings a deleted one back
  local home=$1 role=$2 base=$2_$TAIL k at name state n file note
  k=$(key "$home").$role at=$(at_home "$home") file="$T/wanted.$(key "$home").$role"
  # A role that stands comes first; then the first free name. Google blocks a deleted name for weeks.
  name=$(out "roles.$(key "$home")" | awk -F'\t' -v r="$base" -v t="$(title "$role")" \
    '$2 != "True" && $3 == t && $1 ~ "^" r "(_[2-9])?$" { print $1; exit }')
  permissions "$role" "${home%%:*}" | sort >"$file"
  # The two roles of the setup project also hold what its labels could not.
  note=$(cat "$T/note.$k" 2>/dev/null)
  if [ -n "$name" ]; then
    try "had.$k" gcloud iam roles describe "$name" "$at" --format='value[delimiter="\n"](includedPermissions)' || return 1
    if ! out "had.$k" | tr ';' '\n' | grep . | sort | cmp -s - "$file" ||
      [ "$note" != "$(out "roles.$(key "$home")" | awk -F'\t' -v n="$name" '$1 == n { print $4 }')" ]; then
      try "make.$k" gcloud iam roles update "$name" "$at" --permissions="$(paste -sd, - <"$file")" --description="$note" --stage=GA --quiet || return 1
      changed
    fi
    printf '%s' "$name" >"$T/role.$k"
    return 0
  fi
  for n in '' _2 _3 _4 _5 _6 _7 _8 _9; do
    name=$base$n
    state=$(out "roles.$(key "$home")" | awk -F'\t' -v r="$name" '$1 == r { print ($2 == "True") ? "deleted" : "other" }')
    case $state in
      other) continue ;;
      deleted)
        try "make.$k" gcloud iam roles undelete "$name" "$at" --quiet || continue
        : >"$T/brought-back"
        try "make.$k" gcloud iam roles update "$name" "$at" --permissions="$(paste -sd, - <"$file")" --description="$note" --stage=GA --quiet || return 1
        ;;
      *)
        if ! try "make.$k" gcloud iam roles create "$name" "$at" --title="$(title "$role")" --description="$note" --stage=GA \
          --permissions="$(paste -sd, - <"$file")" --quiet; then
          refused_for "make.$k" 'already exists|marked for deletion|FAILED_PRECONDITION' || return 1
          # Made by the try before, whose answer got lost on the way?
          try "had.$k" gcloud iam roles describe "$name" "$at" --format='value(title,deleted)' &&
            [ "$(out "had.$k" | tr -d '\t')" = "$(title "$role")" ] || continue
          try "make.$k" gcloud iam roles update "$name" "$at" --permissions="$(paste -sd, - <"$file")" --description="$note" --stage=GA --quiet || return 1
        fi
        ;;
    esac
    changed
    printf '%s' "$name" >"$T/role.$k"
    return 0
  done
  return 1
}

# ── What was connected, written down in the setup project ─────────────────────────────────────
# As labels when the project is made. Plain gcloud cannot change a project's labels afterwards, so
# what comes later stands in the descriptions of our two roles there. --remove looks at both: a
# place is written down before anything is given on it, and never taken off.
# One word for a place: o<number>, f<number>, p<number>, b<billing account>, x<number of the project
# that holds the export and its role>, h<number of the organization our roles are in>.
word_of() {
  case $1 in
    p:*) printf 'p%s\n' "$(cut -d: -f3 <<<"$1")" ;;
    b:*) tr '[:upper:]' '[:lower:]' <<<"b${1#b:}" ;;
    *) tr -d ':' <<<"$1" ;;
  esac
}
place_of() {
  case $1 in
    p* | x*) say "p:${1#?}:${1#?}" ;;
    b*) say "b:$(tr '[:lower:]' '[:upper:]' <<<"${1#b}")" ;;
    *) say "${1%"${1#?}"}:${1#?}" ;;
  esac
}
a_word() { grep -E '^([ofpxh][1-9][0-9]{4,19}|b[0-9a-f]{6}-[0-9a-f]{6}-[0-9a-f]{6})$'; } # nothing else goes on to gcloud
words_of() { # <answer that describes the project>
  out "$1" | jq -r '.labels // {} | to_entries[] | select(.key | test("^cloudadapt-place-[0-9]+$"))
    | [(.key | ltrimstr("cloudadapt-place-") | tonumber), .value] | @tsv' 2>/dev/null | sort -n | cut -f2 | tr '_' '\n' | a_word
}
own_words() { # of the setup project; the labels of another connection's project are not ours
  [ "$(label_of setup cloudadapt-connection)" = "$TAIL" ] && words_of setup
  noted_words "p:$SETUP"
}
noted_words() { # <home of the setup project's roles, read before>
  out "roles.$(key "$1")" | cut -f4 | sed -n 's/^Connected: //p' | tr ' ' '\n' | a_word # deleted roles too
}
label_of() { out "$1" | jq -r --arg k "$2" '.labels[$k] // empty' 2>/dev/null; } # <answer> <label>
labels() { # of a new project
  printf 'managed-by=cloudadapt,cloudadapt-connection=%s,cloudadapt-pool=%s%s' "$TAIL" "$POOL" "${LABELS:+,$LABELS}"
  [ -n "$ORG" ] && printf ',cloudadapt-org=%s' "$ORG"
  awk 'NF {
    if (line != "" && length(line) + 1 + length($0) > 63) { printf ",cloudadapt-place-%d=%s", ++n, line; line = "" }
    line = line (line == "" ? "" : "_") $0
  } END { if (line != "") printf ",cloudadapt-place-%d=%s", ++n, line }' "$T/words"
}
write_down() { # what the project's labels do not say, for the descriptions of our two roles in it
  local quota jobs
  quota=$T/note.$(key "p:$SETUP").cloudadaptQuota jobs=$T/note.$(key "p:$SETUP").cloudadaptJobs
  : >"$quota" && : >"$jobs"
  { [ "$(label_of setup cloudadapt-connection)" = "$TAIL" ] && words_of setup
    [ "$(label_of setup cloudadapt-connection)/$(label_of setup cloudadapt-org)" = "$TAIL/$ORG" ] && say "h$ORG"; } | sort -u >"$T/in.labels"
  { cat "$T/words"; [ -n "$FOUND" ] && [ -n "$ORG" ] && say "h$ORG"; } | sort -u | comm -23 - "$T/in.labels" >"$T/extra"
  [ -n "$FOUND" ] && [ -s "$T/extra" ] || return 0
  awk -v one="$quota" -v two="$jobs" 'NF {
    if (length(line) + 1 + length($0) > 245) { if (to == two) { full = 1; exit } printf "Connected:%s", line >to; to = two; line = "" }
    line = line " " $0
  } BEGIN { to = one } END { if (full) exit 1; printf "Connected:%s", line >to }' "$T/extra"
}

# ── The setup project ──────────────────────────────────────────────────────────────────────────
wanted() { case " $WITHOUT " in *" $1 "*) return 1 ;; esac; }
NAMES=('' -2 -3 -4 -5 -6 -7 -8 -9) # of the setup project, behind cloudadapt-<tail>
says_ours() { # the project in $T/setup.out carries our labels for this pool. Anybody can write a label
  [ "$(label_of setup managed-by)" = cloudadapt ] && [ "$(label_of setup cloudadapt-connection)" = "$TAIL" ] &&
    [ "$(label_of setup cloudadapt-pool)" = "$POOL" ]
}
holds_our_sign_in() { # <project>: its pool trusts exactly this command's connection; no stranger knows its audience
  try mine gcloud iam workload-identity-pools providers list --workload-identity-pool="$POOL" --project="$1" --location=global --format=json &&
    [ "$(out mine | jq length)" = 1 ] && [ -z "$(bad_sign_in mine)" ] && same_provider mine
}
root_of() { # <project>: the number of the organization it stands in, or none
  try "root.$1" gcloud projects get-ancestors "$1" --format='value(type,id)' || return 1
  out "root.$1" | awk -F'\t' '$1 == "organization" { o = $2 } END { print (o == "" ? "none" : o) }'
}
stands_with_ours() { # <organization>: a connected project stands there too
  local p
  while IFS= read -r p; do
    [ -z "$p" ] || [ "$(root_of "$(cut -d: -f2 <<<"$p")")" != "$1" ] || return 0
  done <<<"$PLACES"
  return 1
}
is_ours() { # the project in $T/setup.out: 0 made by this setup for this pool, 1 not, 2 ours by its labels but in another place
  local parent id root where
  says_ours || return 1
  parent=$(out setup | jq -r '.parent.id // empty') id=$(out setup | jq -r .projectId)
  # A project of ours stands in this organization ...
  if [ -n "$ORG" ]; then
    [ "$parent" = "$ORG" ] && return 0
    return 2
  fi
  # ... or beside a connected project ...
  [ -n "$parent" ] && grep -qxF "$parent" "$T/parents" 2>/dev/null && return 0
  # ... or somewhere in the organization of one: Google puts it at the top by itself, while the
  # connected ones stand in folders. Whoever manages another organization can let people into it, and
  # we could not see that: only the person can say.
  root=$(root_of "$id") || root=''
  if [ "$root" != none ] && { [ -z "$root" ] || ! stands_with_ours "$root"; }; then
    [ -n "$USE_PROJECT" ] && return 1
    where="stands in the organization $root, and none of the projects you connect does"
    [ -n "$root" ] || where='does not show us which organization it stands in'
    [ -n "$YES" ] && end 1 "The project $id carries our labels, but $where. With --yes we do not decide whose it is. Run this without --yes, or name a project of yours with --project. Nothing was made."
    say ''
    wide 'IS IT YOURS?' "The project $id carries the labels of this setup, but $where. Whoever manages that organization could read what Cloudadapt reads."
    if ! yes_or_no "Is $id your own project?"; then
      printf '%s\t%s\n' "$id" 'it is not yours, as you say' >>"$T/passed"
      return 1
    fi
  fi
  # ... and holds our sign-in, or can be edited by nobody who could not give this access anyway.
  holds_our_sign_in "$id" && return 0
  SETUP=$id NUMBER=$(out setup | jq -r .projectNumber)
  if ! read_policy "p:$SETUP"; then
    printf '%s\t%s\n' "$id" 'we cannot see who can edit it' >>"$T/passed"
  elif who_can_edit && [ ! -s "$T/strangers" ]; then
    return 0
  else
    printf '%s\t%s\n' "$id" "$(some_names "$T/strangers") can edit it" >>"$T/passed"
  fi
  return 1
}
look_for_setup() { # SETUP, NUMBER and FOUND of the project a run before this one made
  local n id ours free='' jobs=()
  FOUND='' FREE=''
  : >"$T/passed"
  # All names, also behind one that is gone: the project knows what earlier runs connected.
  for n in "${NAMES[@]}"; do
    try "name$n" gcloud projects describe "cloudadapt-$TAIL$n" --format=json &
    jobs+=($!)
  done
  wait "${jobs[@]}"
  for n in "${NAMES[@]}"; do
    id=cloudadapt-$TAIL$n
    if [ ! -s "$T/name$n.out" ]; then
      answered "name$n" || end 1 "Google did not say whether the project $id is there. $(why "name$n") Nothing was made."
      # Not there, or somebody else's: Google does not say which. Making it will tell.
      [ -n "$free" ] || free=1 FREE=$n
      continue
    fi
    cp "$T/name$n.out" "$T/setup.out"
    [ "$(out setup | jq -r .lifecycleState)" = ACTIVE ] || continue
    is_ours
    ours=$?
    [ "$ours" = 2 ] && end 1 "The project $id carries our labels, but it does not stand where this setup makes it. Somebody may have moved it. Only if you know that it is yours, run this with --project $id. Nothing was given."
    [ "$ours" = 0 ] || continue
    SETUP=$id NUMBER=$(out setup | jq -r .projectNumber) FOUND=1
    return 0
  done
  SETUP='' NUMBER=''
  return 1
}
make_project() { # or the reason in NOT_MADE
  local n parent=() seen=''
  [ -n "$ORG" ] && parent=(--organization="$ORG")
  for n in "${NAMES[@]}"; do
    [ "$n" = "$FREE" ] && seen=1
    [ -z "$seen" ] && continue
    SETUP=cloudadapt-$TAIL$n
    if try make-project gcloud projects create "$SETUP" ${parent[@]+"${parent[@]}"} --name='Cloudadapt access' \
      --labels="$(labels)" --no-enable-cloud-apis; then
      changed
      NUMBER=''
      try setup gcloud projects describe "$SETUP" --format=json && NUMBER=$(out setup | jq -r .projectNumber)
      [ -n "$NUMBER" ] && return 0
      NOT_MADE="Google does not show the project $SETUP yet. Run this command again in a minute."
      return 1
    fi
    refused_for make-project 'already (in use|exists)|ALREADY_EXISTS' || break
    # One of an earlier run that shows itself only now: what that run connected was not read, so not here.
    if try setup gcloud projects describe "$SETUP" --format=json; then
      [ "$(out setup | jq -r .lifecycleState)" = ACTIVE ] && says_ours && ! cut -f1 "$T/passed" | grep -qxF "$SETUP" || continue
    elif answered setup; then
      continue
    fi
    NOT_MADE="The project $SETUP turned up only now. Run this command again: it then looks into it first."
    return 1
  done
  NOT_MADE="The setup project could not be made. $(why make-project) Name an existing one with --project <id>."
  return 1
}

# ── Who else could let somebody in ─────────────────────────────────────────────────────────────
# Read from Google's own definitions on 2026-12-24: these may change an identity pool or set access.
# Editors and writers may do neither. An owner may set access on projects only.
LETS_IN='^roles/(owner|admin|iam.admin|iam.workloadIdentityPoolAdmin|iam.securityAdmin|resourcemanager.(projectIamAdmin|folderAdmin|organizationAdmin))$'
lets_in() { # <file with bindings>: the people whose roles there can let somebody into the pool
  local role at
  jq -r --arg p "/workloadIdentityPools/$POOL/" '.bindings[]? | .role as $r | .members[] | select(contains($p) | not) | "\($r)\t\(.)"' "$1" >"$T/held"
  cut -f1 "$T/held" | sort -u | while IFS= read -r role; do
    if [[ $role == roles/* ]]; then
      [[ $role =~ $LETS_IN ]] || continue
    else
      # A role the customer wrote: by what it holds, never by its name. Unreadable counts as yes.
      case $role in organizations/*) at=--organization=$(cut -d/ -f2 <<<"$role") ;; *) at=--project=$(cut -d/ -f2 <<<"$role") ;; esac
      if try "custom.$(key "$role")" gcloud iam roles describe "${role##*/}" "$at" --format='value[delimiter="\n"](includedPermissions)'; then
        out "custom.$(key "$role")" | tr ';' '\n' |
          grep -qE 'workloadIdentityPool(s|Providers|ProviderKeys)[.](create|update|undelete|setIamPolicy)$|^resourcemanager[.]projects[.]setIamPolicy$' || continue
      fi
    fi
    awk -F'\t' -v r="$role" '$1 == r { print $2 }' "$T/held"
  done | sort -u
}
could_give() { # <place>: who could give this access there themselves, by rights on it or above it
  local who='^roles/(admin|iam.securityAdmin|resourcemanager.organizationAdmin' id
  id=$(cut -d: -f2 <<<"$1")
  case $1 in
    b:*) who='^roles/(billing.admin' ;;
    f:*) who="$who|resourcemanager.folderAdmin"; try "above.$(key "$1")" gcloud resource-manager folders get-ancestors-iam-policy "$id" --format=json ;;
    p:*) who="$who|resourcemanager.folderAdmin|resourcemanager.projectIamAdmin|owner"; try "above.$(key "$1")" gcloud projects get-ancestors-iam-policy "$id" --format=json ;;
  esac
  [ -s "$T/policy.$(key "$1").out" ] || read_policy "$1"
  {
    out "policy.$(key "$1")"
    out "above.$(key "$1")" | jq -c '.[]? | (.policy // .)' 2>/dev/null
    [ -n "$ORG" ] && [[ $1 != b:* ]] && out "policy.o.$ORG"
  } | jq -r --arg w "$who)\$" '.bindings[]? | select(.role | test($w)) | .members[]' 2>/dev/null | sort -u
}
who_can_edit() { # $T/strangers: rights on the setup project itself; $T/strangers.above: from above it.
  # Both without those who could give this access themselves in every place. ABOVE is empty when we cannot see.
  local p first=1
  ABOVE=1
  : >"$T/strangers.above"
  out "policy.p.$SETUP" >"$T/bindings"
  lets_in "$T/bindings" >"$T/strangers"
  if { [ -n "$ORG" ] && [ -z "$USE_PROJECT" ]; } || [ -n "$(out setup | jq -r '.parent.id // empty')" ]; then
    if [ -n "$ORG" ] && [ -z "$USE_PROJECT" ]; then
      out "policy.o.$ORG" >"$T/bindings"
    elif try above gcloud projects get-ancestors-iam-policy "$SETUP" --format=json; then
      out above | jq '{bindings: [.[] | select(.type != "project") | (.policy // .).bindings[]?]}' >"$T/bindings"
    else
      ABOVE='' && say '{}' >"$T/bindings"
    fi
    lets_in "$T/bindings" >"$T/strangers.above"
  fi
  printf 'user:%s\nserviceAccount:%s\n' "$ME" "$ME" | sort >"$T/me"
  for p in strangers strangers.above; do comm -23 "$T/$p" "$T/me" >"$T/both" && mv "$T/both" "$T/$p"; done
  [ -s "$T/strangers" ] || [ -s "$T/strangers.above" ] || return 0
  while IFS= read -r p; do
    slots 8
    could_give "$p" >"$T/may.$(key "$p")" &
  done <<<"${PLACES:-b:$BILLING}"
  wait_for_all
  while IFS= read -r p; do
    cp "$T/may.$(key "$p")" "$T/may"
    # In every place, not in one of them.
    if [ -n "$first" ]; then cp "$T/may" "$T/trusted"; else comm -12 "$T/trusted" "$T/may" >"$T/both" && mv "$T/both" "$T/trusted"; fi
    first=''
  done <<<"${PLACES:-b:$BILLING}"
  for p in strangers strangers.above; do comm -23 "$T/$p" "$T/trusted" >"$T/both" && mv "$T/both" "$T/$p"; done
}
some_names() { cut -d: -f2- "$1" | head -10 | paste -sd, - | sed 's/,/, /g'; } # <file of members>, on one line
some_of() { # <file of members>: ten at most, one on a line
  sed 's/^/                    /' "$1" | head -10
  [ "$(grep -c . "$1")" -le 10 ] || say "                    and $(($(grep -c . "$1") - 10)) more"
}
the_provider() { # what the pool must trust, as Google writes it back
  jq -nS --arg i "$ISSUER" --arg a "$AUDIENCE" --arg c "$(condition)" '{
    issuer: $i, audiences: [$a], condition: $c,
    mapping: {"google.subject": "assertion.sub + \":\" + assertion.pack"}}'
}
condition() {
  local p list=''
  for p in $PACKS; do list="$list${list:+,}\"$p\""; done
  printf 'assertion.sub == "conn:%s:read" && assertion.pack in [%s]' "$CONNECTION" "$list"
}
# The pool's description names the export's datasets: --remove finds them there.
exports_in_note() { sed -nE 's/.*Export: (.*)$/\1/p' | tr -d ' ' | tr ',' '\n' | grep -E '^[a-z][a-z0-9-]+:[A-Za-z0-9_]+$'; }
noted_exports() { out pool | jq -r '.description // ""' 2>/dev/null | exports_in_note; }
note_for() { # <datasets, one on a line, the newest first>: as many as go into Google's 256 characters
  local note='Read access for Cloudadapt. Disable this pool to stop it at once.' sets='' p
  while IFS= read -r p; do
    [ $((${#note} + ${#sets} + ${#p} + 11)) -le 256 ] && sets="$sets${sets:+, }$p"
  done < <(awk 'NF && !had[$0]++' <<<"$1")
  printf '%s' "$note${sets:+ Export: $sets}"
}
write_note() { # <datasets>
  local note
  note=$(note_for "$1")
  [ "$(out pool | jq -r '.description // ""')" = "$note" ] && return 0
  try note gcloud iam workload-identity-pools update "$POOL" --project="$SETUP" --location=global --description="$note" || return 1
  changed
}
look_at_pool() { # POOL_IS: none, deleted, off or on
  POOL_IS=none
  try pool gcloud iam workload-identity-pools describe "$POOL" --project="$SETUP" --location=global --format=json || { : >"$T/pool.out"; return 0; }
  POOL_IS=$(out pool | jq -r 'if .state == "DELETED" then "deleted" elif .disabled then "off" else "on" end')
}
same_provider() { # <answer that lists one provider>
  out "$1" | jq -S '.[0] | {issuer: .oidc.issuerUri, audiences: .oidc.allowedAudiences, condition: .attributeCondition, mapping: .attributeMapping}' |
    cmp -s - <(the_provider)
}
bad_sign_in() { # <answer that lists the pool's providers>: what in it is not from this setup, in words
  if out "$1" | jq -e --arg p "/providers/$PROVIDER" 'any(.[]; .name | endswith($p) | not)' >/dev/null; then
    say "The pool $POOL in $SETUP lets in somebody beside Cloudadapt. Take that provider away, or run this with another --project."
  elif out "$1" | jq -e 'any(.[]; (.oidc.jwksJson // "") != "")' >/dev/null; then
    say "The sign-in $POOL in $SETUP trusts a key that somebody put there by hand. Whoever holds that key could read what Cloudadapt reads. Take everything away with --remove, then set it up again in a new project."
  elif out "$1" | jq -e 'any(.[]; .disabled == true)' >/dev/null; then
    say "Somebody switched off the provider $PROVIDER of the pool $POOL in $SETUP. This setup does not switch it on. If you want that: gcloud iam workload-identity-pools providers update-oidc $PROVIDER --workload-identity-pool=$POOL --project=$SETUP --location=global --no-disabled"
  fi
}
make_sign_in() { # the pool and its one provider; stops when anybody else is let in
  local at=(--project="$SETUP" --location=global) bad verb
  [ "$POOL_IS" = none ] && [ -n "$FOUND" ] && look_at_pool
  case $POOL_IS in
    none)
      try make-pool gcloud iam workload-identity-pools create "$POOL" "${at[@]}" --display-name=Cloudadapt \
        --description="$(note_for "$EXPORT")" || return 1
      POOL_AT=$SECONDS
      changed
      say '[]' >"$T/providers.out"
      ;;
    *)
      if [ "$POOL_IS" = deleted ]; then
        try make-pool gcloud iam workload-identity-pools undelete "$POOL" "${at[@]}" || return 1
        POOL_AT=$SECONDS
        changed
      fi
      try providers gcloud iam workload-identity-pools providers list --workload-identity-pool="$POOL" "${at[@]}" --format=json || return 1
      ;;
  esac
  bad=$(bad_sign_in providers)
  [ -z "$bad" ] || halt "$bad"
  verb=''
  if [ "$(out providers | jq length)" = 0 ]; then
    verb=create-oidc
  elif ! same_provider providers; then
    verb=update-oidc
  fi
  if [ -n "$verb" ]; then
    try provider gcloud iam workload-identity-pools providers "$verb" "$PROVIDER" --workload-identity-pool="$POOL" "${at[@]}" \
      --issuer-uri="$ISSUER" --allowed-audiences="$AUDIENCE" --attribute-condition="$(condition)" \
      --attribute-mapping='google.subject=assertion.sub + ":" + assertion.pack' || return 1
    changed
  fi
  # Written down before it is given: --remove finds it also after a run that was cut off.
  [ "$POOL_IS" = none ] || write_note "$KEEP" || return 1
  if [ "$POOL_IS" = deleted ] || [ -n "$TURN_ON" ]; then
    try make-pool gcloud iam workload-identity-pools update "$POOL" "${at[@]}" --no-disabled || return 1
    changed
  fi
}

# ── The billing export ─────────────────────────────────────────────────────────────────────────
Q=(bq --quiet --headless)
export_in() { # <project>: its datasets that hold a table of Google's export
  local p=$1 d
  if ! try "sets.$p" "${Q[@]}" --project_id="$p" ls --datasets --max_results=1000 --format=json; then
    refused_for "sets.$p" "$SERVICE_OFF" || say "$p" >"$T/unlooked.$p"
    return
  fi
  out "sets.$p" | jq -r '.[]?.datasetReference.datasetId' 2>/dev/null |
    awk '{ print (tolower($0) ~ /bill|cost|export|finops/ ? 0 : 1) "\t" $0 }' | sort -s -k1,1n | cut -f2 | head -40 >"$T/datasets.$p"
  while IFS= read -r d; do
    if ! try "tables.$p.$d" "${Q[@]}" --project_id="$p" ls --max_results=1000 --format=json "$p:$d"; then
      say "$p" >"$T/unlooked.$p"
    elif out "tables.$p.$d" | jq -e 'any(.[]?; .tableReference.tableId | startswith("gcp_billing_export"))' >/dev/null 2>&1; then
      printf '%s:%s\t%s in project %s\n' "$p" "$d" "$d" "$p"
    fi
  done <"$T/datasets.$p"
}
number_of() { # <project>: the line back names it by its number
  try "number.$1" gcloud projects describe "$1" --format='value(projectNumber)' && out "number.$1" | grep -E '^[1-9][0-9]{5,18}$'
}
only_numbered() { # <file of "project...">: leaves out, and notes, the projects whose number we cannot read
  local p
  cut -f1 "$1" | cut -d: -f1 | sort -u >"$T/unasked"
  while IFS= read -r p; do
    slots 8
    { number_of "$p" >/dev/null || say "$p" >"$T/nonumber.$p"; } &
  done <"$T/unasked"
  wait
  cat "$T"/nonumber.* 2>/dev/null | sort -u >"$T/nonumber"
  [ -s "$T/nonumber" ] || return 0
  awk -F'[:\t]' 'NR == FNR { no[$1] = 1; next } !($1 in no)' "$T/nonumber" "$1" >"$1.numbered"
  mv "$1.numbered" "$1"
}
look_for_export() { # a list to choose from. Never in the setup project: --remove deletes that one
  local p
  case $KIND in
    projects) cut -d: -f2 <<<"$PLACES" >"$T/pays" ;;
    *)
      # The projects this billing account pays for: the export stands in one of them, by Google's advice.
      [ -n "$BILLING" ] && try paid gcloud billing projects list --billing-account="$BILLING" --format='value(projectId)'
      out paid | awk '{ print (tolower($0) ~ /bill|cost|finops|admin/ ? 0 : 1) "\t" $0 }' | sort -s -k1,1n | cut -f2 | head -"$MOST_PLACES" >"$T/pays"
      ;;
  esac
  grep -vE "^cloudadapt-$TAIL(-[2-9])?\$" "$T/pays" | plain_ids >"$T/look"
  while IFS= read -r p; do
    [ -z "$p" ] && continue
    slots 8
    export_in "$p" >"$T/export.$p" &
  done <"$T/look"
  wait
  cat "$T"/export.* 2>/dev/null | grep . | sort -u >"$T/exports"
  [ ! -s "$T/exports" ] || only_numbered "$T/exports"
  # None to offer: then one of the projects is asked for, to hold a new one.
  [ -s "$T/exports" ] || only_numbered "$T/look"
}
change_access() { # <project:dataset> <jq arguments...>: writes the dataset's access list anew
  local set=$1 i n
  n=set.$(key "$1")
  shift
  for i in 1 2 3 4 5; do
    try "$n" "${Q[@]}" --project_id="${set%%:*}" show --format=prettyjson "$set" || return 1
    out "$n" | jq "$@" >"$T/$n.new"
    out "$n" | jq .access | cmp -s - <(jq .access "$T/$n.new") && return 0
    # With the version that was read: a change by somebody else in between is not lost, we look again.
    try "$n.write" "${Q[@]}" --project_id="${set%%:*}" update --etag="$(jq -r .etag "$T/$n.new")" --source "$T/$n.new" "$set" && { changed; return 0; }
    cp "$T/$n.write.err" "$T/$n.err"
    refused_for "$n" 'Precondition check failed' || return 1
    sleep "$i"
  done
  return 1
}
give_export() { # <project:dataset>
  local home role m n
  m=$(who bill) n=set.$(key "$1")
  home=o:$ORG
  [ "$KIND" = projects ] && home=p:${1%%:*}
  # An organization's is being made beside this one: never twice.
  if ! role_ready "$home" cloudadaptBillRows; then
    read_roles "$home"
    make_role "$home" cloudadaptBillRows || { cp "$T/make.$(key "$home").cloudadaptBillRows.err" "$T/$n.err"; return 1; }
  fi
  role=$(role_path "$home" cloudadaptBillRows)
  # shellcheck disable=SC2016 # jq's own variables
  change_access "$1" --arg m "$m" --arg r "$role" \
    '.access |= (map(select(.iamMember != $m or .role == $r)) | if any(.[]; .iamMember == $m) then . else . + [{role: $r, iamMember: $m}] end)' || return 1
  say "dataset $1" >>"$T/given"
}
choose_export() { # EXPORT, and MAKE when its dataset is still to be made
  local before names region
  if [ -n "$EXPORT" ]; then
    try there "${Q[@]}" --project_id="${EXPORT%%:*}" show --format=prettyjson "$EXPORT" || ! refused_for there '[Nn]ot found' ||
      end 1 "There is no dataset ${EXPORT#*:} in the project ${EXPORT%%:*}. Look at the name, or let us make one with --export-project ${EXPORT%%:*}. Nothing was made."
    return 0
  fi
  if [ -z "$EXPORT_PROJECT" ]; then
    # The one of the run before: chosen then, or made then and still empty.
    before=$(noted_exports | head -1)
    if [ -n "$before" ] && { cut -f1 "$T/exports" | grep -qxF "$before" || { [ ! -s "$T/exports" ] && try there "${Q[@]}" --project_id="${before%%:*}" show --format=prettyjson "$before"; }; }; then
      EXPORT=$before
      return 0
    fi
    if [ -s "$T/exports" ]; then
      if pick 'Which billing export?' "$T/exports"; then EXPORT=$PICKED; return 0; fi
      NO_EXPORT='several were found. Name one with --export <project>:<dataset>'
      return 1
    fi
    [ -n "$YES" ] && return 1
    say ''
    say 'Billing export: none found. Cloudadapt reads your costs from it, and a connection is finished only'
    say 'once it is there. We can make the empty dataset for it, billing_export. Google fills in last month'
    say 'only for its EU and US groups. Which project should hold it?'
    awk '{ print $0 "\t" $0 }' "$T/look" >"$T/choices"
    grep -q . "$T/choices" && pick 'Which one?' "$T/choices" && EXPORT_PROJECT=$PICKED
    [ -n "$EXPORT_PROJECT" ] || return 1
    if [ -z "$LOCATION" ]; then
      read -r -p 'Kept in the EU. Type us to keep it in the US: ' region || true
      case $region in us | US) LOCATION=US ;; esac
    fi
  fi
  : "${LOCATION:=EU}"
  EXPORT=$EXPORT_PROJECT:billing_export
  if ! try there "${Q[@]}" --project_id="$EXPORT_PROJECT" show --format=prettyjson "$EXPORT"; then
    MAKE=1
    return 0
  fi
  # A dataset of that name that we did not make: it may hold anything.
  if try tables "${Q[@]}" --project_id="$EXPORT_PROJECT" ls --max_results=1000 --format=json "$EXPORT"; then
    names=$(out tables | jq -r '.[]?.tableReference.tableId' 2>/dev/null)
  else
    names='tables that we cannot see'
  fi
  [ -z "$names" ] || grep -q '^gcp_billing_export' <<<"$names" && return 0
  say ''
  say "The project $EXPORT_PROJECT already has a dataset billing_export, with no export of Google's in it."
  say "It holds: $(head -5 <<<"$names" | paste -sd, - | sed 's/,/, /g')$([ "$(grep -c . <<<"$names")" -le 5 ] || say " and more"). We could then read all of it."
  [ -z "$YES" ] && yes_or_no 'Use it all the same?' && return 0
  EXPORT=''
  NO_EXPORT="the dataset billing_export in $EXPORT_PROJECT holds something else. Name another project with --export-project"
  return 1
}
make_export() { # an empty dataset: switching the export on stays by hand, Google has no command for it
  local region
  try dataset "${Q[@]}" --project_id="$EXPORT_PROJECT" --location="$LOCATION" mk --dataset "$EXPORT" && { changed; return 0; }
  refused_for dataset 'already exists' && return 0
  refused_for dataset 'resourceLocations|[Ll]ocation.*(constraint|violat)|(constraint|violat).*[Ll]ocation' || return 1
  try places gcloud resource-manager org-policies describe gcp.resourceLocations --project="$EXPORT_PROJECT" --effective --format=json
  region=$(out places | jq -r '.listPolicy.allowedValues[]?' | sed -E 's/^in://; s/-locations$//' | grep -E '^[a-z]+-[a-z]+[0-9]+$' | head -1)
  [ -n "$region" ] || return 1
  say "      Your organization allows only some places. We make the dataset in $region. Google then adds no past costs: your history starts today."
  try dataset "${Q[@]}" --project_id="$EXPORT_PROJECT" --location="$region" mk --dataset "$EXPORT" || return 1
  changed
}
wait_for_all() { while [ "$(jobs -r | grep -c .)" -gt 0 ]; do sleep 0.2; done; }

# ── Options ────────────────────────────────────────────────────────────────────────────────────
DO=setup YES='' CONNECTION='' AUDIENCE='' ISSUER='' HOST='' ASK='' SCOPE='' WITHOUT='' ORG='' FOLDERS='' PROJECTS='' ORG_NAME=''
BILLING='' MAY_BILL='' EXPORT='' EXPORT_PROJECT='' EXPORT_HOME='' MAKE='' NO_EXPORT='' LOCATION='' LABELS='' USE_PROJECT='' POOL='' ONE_POOL='' POOL_IS=none
QUOTA='' SETUP='' NUMBER='' PLACES='' KIND='' FREE='' FOUND='' NEW='' TURN_ON='' ABOVE=1 GIVEN_SCOPE='' NAMED_BILL='' NAMED_EXPORT='' EXPORTS='' KEEP='' NOT_MADE=''
wrong() { say "$1" >&2; say 'Copy the command again from Cloudadapt.' >&2; exit 3; }
while [ $# -gt 0 ]; do
  case $1 in
    --yes) YES=1; shift; continue ;;
    --bill-only) GIVEN_SCOPE=bill; shift; continue ;;
    --stop | --start | --print | --remove | --explain) DO=${1#--}; shift; continue ;;
    --*) [ $# -ge 2 ] || wrong "$1 needs a value." ;;
    *) wrong "Not an option: $1" ;;
  esac
  case $1 in
    --connection) CONNECTION=$2 ;;
    --audience) AUDIENCE=$2 ;;
    --issuer) ISSUER=$2 ;;
    --host) HOST=$2 ;;
    --ask) ASK=$2 ;;
    --scope) GIVEN_SCOPE=$2 ;;
    --pool) POOL=$2 ONE_POOL=$2 ;;
    --organization) ORG=$2 ;;
    --folder) FOLDERS="$FOLDERS $2" SCOPE=folders ;;
    --project-scope) PROJECTS="$PROJECTS $2" SCOPE=projects ;;
    --billing-account) BILLING=$2 NAMED_BILL=1 ;;
    --project) USE_PROJECT=$2 ;;
    --without) WITHOUT=${2//,/ } ;;
    --labels) LABELS=$2 ;;
    --export) EXPORT=$2 NAMED_EXPORT=1 EXPORTS="$EXPORTS $2" ;;
    --export-project) EXPORT_PROJECT=$2 NAMED_EXPORT=1 ;;
    --export-location) LOCATION=$2 ;;
    *) wrong "Not an option: $1" ;;
  esac
  shift 2
done

if [ "$DO" = explain ]; then
  explain
  say '' && say 'In your Google Cloud each name ends in the last 8 characters of the connection, cloudadaptCore_1a2b3c4d for'
  say 'example: no other connection shares these roles.'
  say '' && say "Google services switched on in the setup project:"
  for p in $SERVICES_FIRST $SERVICES_MORE $SERVICE_FIGURES; do say "  $p"; done
  say 'and to read usage, which needs a billing account on that project:'
  for p in $SERVICES_USAGE; do say "  $p"; done
  exit 0
fi
shape() { [[ $2 =~ ^$3$ ]] || wrong "$1 is not in the form we wrote it."; }
shape --connection "$CONNECTION" '[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}'
TAIL=${CONNECTION: -8}
[ -n "$POOL" ] || POOL=cloudadapt-$TAIL
shape --pool "$POOL" "cloudadapt-$TAIL(-w[1-9])?"
[ -z "$ORG" ] || shape --organization "$ORG" '[1-9][0-9]{5,18}'
[ -z "$BILLING" ] || shape --billing-account "$BILLING" '[0-9A-F]{6}-[0-9A-F]{6}-[0-9A-F]{6}'
# By its number too: that is what the pasted line holds.
[ -z "$USE_PROJECT" ] || shape --project "$USE_PROJECT" '([a-z][a-z0-9-]{4,28}[a-z0-9]|[1-9][0-9]{5,18})'
for p in $EXPORTS; do shape --export "$p" '[a-z][a-z0-9-]{4,28}[a-z0-9]:[A-Za-z0-9_]+'; done
[ "$DO" != setup ] || [ "$(wc -w <<<"$EXPORTS")" -le 1 ] || wrong 'Only one --export at a time.'
[ -z "$EXPORT_PROJECT" ] || shape --export-project "$EXPORT_PROJECT" '[a-z][a-z0-9-]{4,28}[a-z0-9]'
[ -z "$LABELS" ] || shape --labels "$LABELS" '[a-z][a-z0-9_-]{0,62}=[a-z0-9_-]{0,63}(,[a-z][a-z0-9_-]{0,62}=[a-z0-9_-]{0,63}){0,9}'
case ,$LABELS in *,managed-by=* | *,cloudadapt-connection=* | *,cloudadapt-pool=* | *,cloudadapt-org=* | *,cloudadapt-place-*) wrong '--labels names a label that this setup writes itself.' ;; esac
[ -z "$LOCATION" ] || shape --export-location "$LOCATION" '[A-Za-z0-9-]{2,40}'
for p in $FOLDERS; do shape --folder "$p" '[1-9][0-9]{5,18}'; done
for p in $PROJECTS; do shape --project-scope "$p" '([a-z][a-z0-9-]{4,28}[a-z0-9]|[1-9][0-9]{5,18})'; done
{ [ -z "$FOLDERS" ] || [ -z "$PROJECTS" ]; } && { [ -z "$GIVEN_SCOPE" ] || [ -z "$SCOPE" ] || [ "$GIVEN_SCOPE" = "$SCOPE" ]; } ||
  wrong 'The options name two different scopes: --folder belongs to --scope folders, --project-scope to --scope projects.'
SCOPE=${SCOPE:-$GIVEN_SCOPE}
FOLDERS_NAMED=$FOLDERS PROJECTS_NAMED=$PROJECTS
for p in $WITHOUT; do shape --without "$p" '(prices|usage|bigquery|recommender)'; done
if [ "$DO" = setup ]; then
  shape --audience "$AUDIENCE" 'cloudadapt:[0-9a-f]{32}'
  shape --issuer "$ISSUER" 'https://[a-z0-9]([a-z0-9.-]*[a-z0-9])?'
  shape --host "$HOST" 'https://([a-z0-9-]+[.])*cloudadapt[.]io'
  shape --ask "$ASK" '[A-Za-z0-9_-]{22}'
  shape --scope "${SCOPE:=organization}" '(organization|folders|projects|bill)'
  for p in "${EXPORT%%:*}" "$EXPORT_PROJECT"; do
    [[ $p =~ ^cloudadapt-$TAIL(-[2-9])?$ ]] && end 1 "The export cannot live in $p: --remove deletes that project, and Google never writes past costs a second time. Name another one. Nothing was made."
  done
fi
for p in gcloud bq curl jq; do
  command -v "$p" >/dev/null || end 1 "This needs $p. Google's Cloud Shell has it: run the command there."
done

T=$(mktemp -d) || exit 1
UNDOING=''
trap 'rm -rf "$T"' EXIT
SELF="--connection $CONNECTION${USE_PROJECT:+ --project $USE_PROJECT}"
REMOVE="bash cloudadapt-gcp.sh --remove $SELF"
what_stands() { # after a yes: what this run leaves behind, and how to take it away
  if [ -s "$T/given" ]; then
    say "Cloudadapt has access already on: $(sort -u "$T/given" | paste -sd, - | sed 's/,/, /g'). Run the same command again to go on, or take it away:  $REMOVE"
  elif [ -e "$T/changed" ]; then
    say "Nothing was given. What was made so far stays. Run the same command again to go on, or take it away:  $REMOVE"
  else
    say "Nothing was given."
  fi
}
halt() { # <why>
  local code=1
  [ -s "$T/given" ] && code=2
  { end_below $$; wait; } 2>/dev/null
  end "$code" "$1 $(what_stands)"
}
end_below() { # the calls to Google that still run: one of them could give something after our last word
  local c
  for c in $(pgrep -P "$1" 2>/dev/null); do
    end_below "$c"
    kill "$c" 2>/dev/null
  done
}
stopped() {
  trap '' INT TERM
  { end_below $$; wait; } 2>/dev/null
  [ -n "$UNDOING" ] && end 130 "Stopped half way. Run it again to take away the rest:  $REMOVE"
  end 130 "Stopped. $(what_stands)$([ -e "$T/changed" ] && say ' A call to Google that was under way may still have gone through.')"
}
trap stopped INT TERM
ME=$(gcloud config get-value account 2>/dev/null)
[ -n "$ME" ] || end 1 'You are not signed in to Google Cloud here. Run this in Cloud Shell.'
SIGNED_IN=$ME
AS=$(gcloud config get-value auth/impersonate_service_account 2>/dev/null)
[ -n "$AS" ] && SIGNED_IN="$ME, acting as $AS" ME=$AS
case $ME in *.gserviceaccount.com) MEMBER=serviceAccount:$ME ;; *) MEMBER=user:$ME ;; esac

# ── Stop, start, print, remove ─────────────────────────────────────────────────────────────────
# Without --pool all of these mean the whole connection: after a widening it has a second pool, in a
# project of its own. What is said follows what was read back, never what was asked for.
unseen() { # <name of the question> <words>: not known. A plain "you may not" stays so for this person
  say "$2" >>"$T/unseen"
  ! answered "$1" || say "$2" >>"$T/forbidden"
}
look_into() { # <project>: "project<tab>number<tab>made<tab>pool<tab>on or off<tab>chosen" for each pool in it
  local s=setup.$1 id number made='' has=''
  if ! try "$s" gcloud projects describe "$1" --format=json; then
    # Of a name we only try, "no" is an answer. Of one that was given to us or that Google listed, it is not.
    { [ "$1" = "$USE_PROJECT" ] || grep -qxF "$1" "$T/listed.out" || ! answered "$s"; } && unseen "$s" "the project $1"
    return 0
  fi
  [ "$(out "$s" | jq -r .lifecycleState)" = ACTIVE ] || return 0
  id=$(out "$s" | jq -r .projectId) number=$(out "$s" | jq -r .projectNumber)
  if [ "$(label_of "$s" cloudadapt-connection)" = "$TAIL" ]; then
    [ "$(label_of "$s" managed-by)" = cloudadapt ] && made=1
  elif [ "$1" != "$USE_PROJECT" ]; then
    return 0
  fi
  cp "$T/$s.out" "$T/project.$id.out"
  if ! try "pools.$id" gcloud iam workload-identity-pools list --project="$id" --location=global --format=json; then
    # A run that was cut off early: the service that holds pools is not even on.
    refused_for "pools.$id" "$SERVICE_OFF" || unseen "pools.$id" "the project $id"
    say '[]' >"$T/pools.$id.out"
  fi
  out "pools.$id" | jq -r --arg all "^cloudadapt-$TAIL(-w[1-9])?\$" --arg one "$ONE_POOL" '.[] | (.name | split("/") | last) as $n
    | select((.state // "ACTIVE") == "ACTIVE" and ($n | test($all)))
    | [$n, (if .disabled then "off" else "on" end), (if $one == "" or $one == $n then "1" else "0" end)] | @tsv' >"$T/in.$id"
  while IFS=$'\t' read -r p state chosen; do
    has=1
    printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$id" "$number" "${made:-0}" "$p" "$state" "$chosen"
  done <"$T/in.$id"
  [ -n "$has" ] || [ -z "$made" ] || { [ -n "$ONE_POOL" ] && [ "$(label_of "$s" cloudadapt-pool)" != "$ONE_POOL" ]; } ||
    printf '%s\t%s\t1\t-\tnone\t1\n' "$id" "$number"
}
find_setups() { # $T/setups: every setup of this connection that the person can see
  local n p
  : >"$T/unseen"
  try listed gcloud projects list --filter="labels.cloudadapt-connection=$TAIL AND lifecycleState=ACTIVE" --format='value(projectId)' ||
    say "Google's list of your projects" >>"$T/unseen"
  {
    [ -n "$USE_PROJECT" ] && say "$USE_PROJECT"
    for n in '' -2 -3 -4 -5 -6 -7 -8 -9; do say "cloudadapt-$TAIL$n"; done
    out listed
  } | sort -u >"$T/candidates"
  while IFS= read -r p; do
    [ -z "$p" ] && continue
    slots 8
    look_into "$p" >"$T/found.$p" &
  done <"$T/candidates"
  wait_for_all
  cat "$T"/found.* 2>/dev/null | sort -u >"$T/setups"
  awk -F'\t' '$6 == 1' "$T/setups" >"$T/chosen"
}
switch() { # <on or off>: every chosen pool, then what Google says they are, in $T/after
  local id number made pool state chosen i flag=--disabled
  [ "$1" = on ] && flag=--no-disabled
  while IFS=$'\t' read -r id number made pool state chosen; do
    [ "$pool" = - ] && continue
    slots 8
    {
      if [ "$chosen" = 1 ] && [ "$state" != "$1" ]; then
        try "switch.$id.$pool" gcloud iam workload-identity-pools update "$pool" --project="$id" --location=global "$flag" || true
        # Google shows the change a moment later now and then (seen 2026-12-24).
        for i in 0 1 2 3 4 5; do
          sleep "$i"
          try "is.$id.$pool" gcloud iam workload-identity-pools describe "$pool" --project="$id" --location=global --format=json &&
            state=$(out "is.$id.$pool" | jq -r 'if .disabled then "off" else "on" end')
          [ "$state" = "$1" ] && break
          [ -s "$T/switch.$id.$pool.out" ] || break # refused: nothing to wait for
        done
      fi
      printf '%s\t%s\t%s\n' "$state" "$pool" "$id" >"$T/state.$id.$pool"
    } &
  done <"$T/setups"
  wait_for_all
  cat "$T"/state.* >"$T/after" 2>/dev/null
}
pools_that_are() { # <on or off>, one on a line
  awk -F'\t' -v s="$1" '$1 == s { print "  " $2 " in the project " $3 }' "$T/after"
}
inside() { # <project of ours>: what it holds that is not ours. Not being able to look counts as something.
  local p=$1
  grep -qxF "the project $p" "$T/unseen" && say 'we could not look for sign-ins'
  out "pools.$p" | jq -r --arg ours "^cloudadapt-$TAIL(-w[1-9])?\$" '.[] | (.name | split("/") | last) | select(test($ours) | not) | "the sign-in \(.)"'
  if ! try "on.$p" gcloud services list --enabled --project="$p" --format='value(config.name)'; then
    say 'we could not see its services'
    return
  fi
  # With no service on, nothing can stand in it.
  out "on.$p" | grep -q . || return
  out "on.$p" | grep -vxE "$(tr ' ' '|' <<<"$SERVICES_FIRST $SERVICES_MORE $SERVICE_FIGURES $SERVICES_USAGE $SERVICES_ALONG" | sed 's/[.]/[.]/g')" | sed 's/^/the service /'
  if out "on.$p" | grep -qx bigquery.googleapis.com; then
    if try "sets.$p" "${Q[@]}" --project_id="$p" ls --datasets --max_results=1000 --format=json; then
      out "sets.$p" | jq -r '.[]?.datasetReference.datasetId | "the dataset \(.)"' 2>/dev/null
    else
      say 'we could not look for datasets'
    fi
  fi
  if out "on.$p" | grep -qx cloudasset.googleapis.com &&
    try "things.$p" gcloud asset search-all-resources --scope="projects/$p" --project="$p" --format='value(assetType,displayName)'; then
    # The default network and service account come from Google with the billing link.
    out "things.$p" | awk -F'\t' -v known="$(tr ' ' '|' <<<"$KINDS_ALONG")" '
      $1 ~ "^(" known ")$" || $2 == "Compute Engine default service account" { next }
      $1 ~ /^compute[.]googleapis[.]com.(Network|Subnetwork)$/ && $2 == "default" { next }
      $1 ~ /^compute[.]googleapis[.]com.Route$/ && $2 ~ /^default-route-/ { next }
      $1 ~ /^compute[.]googleapis[.]com.Firewall$/ && $2 ~ /^default-allow-(icmp|internal|rdp|ssh)$/ { next }
      !had[$1 $2]++ { print "a resource, " $1 " " $2 }'
  else
    say 'we could not look for resources'
  fi
}

if [ "$DO" != setup ]; then
  find_setups
  POOLS="cloudadapt-$TAIL(-w[1-9])?"
  [ -n "$ONE_POOL" ] && POOLS=$ONE_POOL
  could_not_see() { # UNSEEN and what to do about it, in words
    UNSEEN='' AGAIN='Run --remove again.'
    [ -s "$T/forbidden" ] && AGAIN="Another try of yours does not help: somebody who may see $(sort -u "$T/forbidden" | paste -sd, - | sed 's/,/, /g') has to run --remove."
    [ -s "$T/unseen" ] && UNSEEN="We could not look into $(sort -u "$T/unseen" | paste -sd, - | sed 's/,/, /g')."
  }
  could_not_see

  if [ "$DO" = stop ] || [ "$DO" = start ]; then
    if ! awk -F'\t' '$4 != "-"' "$T/chosen" | grep -q .; then
      end 1 "We found no sign-in of this connection in the projects you can see. If it is in a project of your own, add --project. ${UNSEEN:-Nothing was switched.}"
    fi
    if [ "$DO" = stop ]; then switch off; else switch on; fi
    n=$(grep -c . "$T/after")
    if [ "$DO" = start ]; then
      if grep -q '^off' "$T/after" && [ -z "$ONE_POOL" ]; then
        say 'Still off, Google did not take it:' && pools_that_are off
        exit 2
      fi
      say 'On again:' && pools_that_are on
      say 'It may take a minute until every part of Google knows.'
      exit 0
    fi
    say 'Off:' && pools_that_are off
    if grep -q '^on' "$T/after"; then
      say '' && say 'STILL ON. Cloudadapt can go on reading through:' && pools_that_are on
      [ -n "$ONE_POOL" ] && say 'To switch off everything of this connection, run --stop without --pool.'
      exit 2
    fi
    [ -n "$UNSEEN" ] && end 2 "$UNSEEN A sign-in there may still be on."
    [ -n "$USE_PROJECT" ] || say 'A setup in a project of your own is only found with --project <that project>.'
    end 0 "Switched off: $n of $n sign-ins of this connection that you can see, named above and read back from Google. No token of ours works through them any more. If somebody else set up or widened this connection, another one may stand in a project that you may not see: let them run this too, or disconnect in Cloudadapt. We then stop reading, and a token that is still out ends within 15 minutes."
  fi

  # Where access was given: the labels of every setup project, and the options.
  : >"$T/words"
  while IFS=$'\t' read -r id number _; do
    [ -n "$ORG" ] || [ "$(label_of "project.$id" cloudadapt-connection)" != "$TAIL" ] || ORG=$(label_of "project.$id" cloudadapt-org)
    if [ "$(label_of "project.$id" cloudadapt-connection)" = "$TAIL" ]; then words_of "project.$id" >>"$T/words"; fi
    if read_roles "p:$id"; then
      noted_words "p:$id" >>"$T/words"
    elif ! refused_for "roles.$(key "p:$id")" "$SERVICE_OFF"; then
      unseen "roles.$(key "p:$id")" "the roles of the project $id"
    fi
    [ -n "$ORG" ] || ORG=$(sed -n 's/^h//p' "$T/words" | head -1)
    printf 'p:%s:%s\n' "$id" "$number" >>"$T/own"
  done <"$T/chosen"
  [ -n "$ORG" ] && [ ! -s "$T/words" ] && say "o$ORG" >>"$T/words"
  for p in $FOLDERS; do say "f$p" >>"$T/words"; done
  for p in $PROJECTS; do
    try n gcloud projects describe "$p" --format='value(projectNumber)' && say "p$(out n)" >>"$T/words"
  done
  [ -n "$BILLING" ] && word_of "b:$BILLING" >>"$T/words"
  # The setup project is gone: the one organization says where to look.
  if [ ! -s "$T/words" ] && [ ! -s "$T/chosen" ] && try orgs gcloud organizations list --format='value(name.basename())' && [ "$(out orgs | grep -c .)" = 1 ]; then
    ORG=$(out orgs) && say "o$ORG" >>"$T/words"
  fi
  { grep -v '^h' "$T/words" | sort -u | while IFS= read -r p; do [ -z "$p" ] || place_of "$p"; done; cat "$T/own" 2>/dev/null; } |
    awk -F: '{ k = ($1 == "p") ? $1 $3 : $0 } !had[k]++' >"$T/places"
  QUOTA=$(awk -F'\t' 'NR == 1 { print $1 }' "$T/chosen")
  while IFS= read -r p; do
    slots 8
    read_policy "$p" &
  done <"$T/places"
  wait_for_all
  : >"$T/ours"
  while IFS= read -r p; do
    if out "policy.$(key "$p")" | jq -e type >/dev/null 2>&1; then
      grants_of "$p" "$POOLS" >>"$T/ours"
      continue
    fi
    # A project the customer has deleted since holds nothing any more.
    is_gone "$p" && continue
    # The project that holds the export: we gave nothing on it, only on its dataset.
    grep -qxF "x${p##*:}" "$T/words" && ! grep -qxF "$(word_of "$p")" "$T/words" && continue
    # Refused: this person may not see it, today or tomorrow. Anything else may answer the next time.
    answered "policy.$(key "$p")" || say "who has access to the $(named "$p")" >>"$T/unseen"
    left_out "We cannot see who has access to the $(named "$p"). A grant of ours that still stands there opens nothing without the sign-in. Whoever may see it runs:  bash cloudadapt-gcp.sh --$DO --connection $CONNECTION $(sed -e 's/^o:/--organization /' -e 's/^f:/--folder /' -e 's/^b:/--billing-account /' -e 's/^p:\([^:]*\).*/--project-scope \1/' <<<"$p")${ONE_POOL:+ --pool $ONE_POOL}"
  done <"$T/places"
  # The datasets of the export are written down in the pool's description.
  { tr ' ' '\n' <<<"$EXPORTS" | grep .
    while IFS=$'\t' read -r id _ _ pool _; do
      out "pools.$id" | jq -r --arg n "/$pool" '.[] | select(.name | endswith($n)) | .description // ""' | exports_in_note
    done <"$T/chosen"; } | sort -u >"$T/sets"

  could_not_see
  if [ "$DO" = print ]; then
    say 'Sign-ins of this connection that you can see:'
    awk -F'\t' '$4 != "-" { print "  " $4 " in the project " $1 ", " ($5 == "on" ? "on" : "switched off") }' "$T/chosen"
    say "Export:  $(paste -sd, - <"$T/sets" | sed 's/,/, /g')"
    say '' && say 'Access that stands at Google now:'
    while IFS=$'\t' read -r p r m; do say "  $(named "$p")  ${r##*/}  ${m##*:}"; done <"$T/ours"
    cut -f2 "$T/ours" | sort -u | while IFS= read -r r; do
      say '' && say "$r"
      case $r in
        organizations/*) try print gcloud iam roles describe "${r##*/}" --organization="$(cut -d/ -f2 <<<"$r")" --format='value[delimiter="\n"](includedPermissions)' ;;
        *) try print gcloud iam roles describe "${r##*/}" --project="$(cut -d/ -f2 <<<"$r")" --format='value[delimiter="\n"](includedPermissions)' ;;
      esac
      out print | tr ';' '\n' | sed 's/^/  /'
    done
    [ -n "$UNSEEN" ] && end 2 "$UNSEEN"
    [ -e "$T/left" ] && exit 2
    exit 0
  fi

  # Remove.
  ROLES_LEFT='' # by a run before this one, of somebody who could not see them
  [ -z "$ONE_POOL" ] && [ -n "$ORG" ] && read_roles "o:$ORG" &&
    out "roles.o.$ORG" | awk -F'\t' '$2 != "True" { print $1 }' | grep -qE '^cloudadapt(Core|Usage|Bigquery|Recommender|Bill|BillRows|Prices)_' && ROLES_LEFT=1
  if [ ! -s "$T/chosen" ] && [ ! -s "$T/ours" ] && [ ! -s "$T/sets" ] && [ -z "$ROLES_LEFT" ]; then
    { [ -e "$T/left" ] || [ -n "$UNSEEN" ]; } && end 2 "We found nothing of this connection, but we could not look everywhere. $UNSEEN"
    end 0 'We found nothing of this connection, but we looked only where you may see. If you know where Cloudadapt had access, name it: --organization, --folder (with its --organization, which holds the roles), --project-scope or --billing-account. A setup in a project of your own is found with --project.'
  fi
  # A project we made goes as a whole, but only when nothing else is in it.
  : >"$T/whole"
  cut -f1,3 "$T/chosen" | sort -u | while IFS=$'\t' read -r id made; do
    [ "$made" = 1 ] || continue
    awk -F'\t' -v id="$id" '$1 == id && $6 != 1' "$T/setups" | grep -q . && continue
    inside "$id" >"$T/inside.$id"
    [ -s "$T/inside.$id" ] || [ -s "$T/unseen" ] || say "$id" >>"$T/whole"
  done
  say 'This will take away'
  while IFS=$'\t' read -r id _ _ pool _; do
    [ "$pool" = - ] || say "  the sign-in $pool in the project $id"
  done <"$T/chosen"
  while IFS= read -r id; do say "  the project $id, which holds nothing else"; done <"$T/whole"
  SIGN_INS=$(cut -f4 "$T/chosen" | grep -vxc -- -)
  [ -s "$T/ours" ] && say "  $(grep -c . "$T/ours") grants of ours$([ -n "$UNSEEN$ONE_POOL" ] || say ', and our roles')"
  [ -s "$T/ours" ] || [ -n "$UNSEEN" ] || [ -z "$ROLES_LEFT" ] || say "  our roles in the $(named "o:$ORG"), which nobody holds as far as we can see"
  while IFS= read -r p; do say "  our access to $p. The dataset stays: Google cannot write past costs a second time"; done <"$T/sets"
  for p in "$T"/inside.*; do
    [ -s "$p" ] || continue
    say ''
    if grep -qv '^we could not' "$p"; then
      say "The project ${p##*/inside.} stays, because it holds more than our setup:"
    else
      say "The project ${p##*/inside.} stays, because we could not see all that is in it:"
    fi
    some_of "$p"
  done
  [ -n "$UNSEEN" ] && say '' && say "$UNSEEN So this switches off and takes back what we see, and deletes nothing."
  [ "$SIGN_INS" != 0 ] || { say '' && say 'We saw no sign-in of this connection. If it is in a project of your own, run this again with --project <that project>. We may then not know of a billing account, a folder or a single project where we had access. Name it, so that we look there: --billing-account, --folder, --project-scope.'; }
  yes_or_no 'Continue?' || end 1 'Nothing was taken away.'
  UNDOING=1
  # The sign-in goes first: from there nothing of ours works, whatever happens after it.
  switch off
  while IFS=$'\t' read -r id _ _ pool _; do
    [ "$pool" = - ] && continue
    grep -qxF "off	$pool	$id" "$T/after" || end 1 "The sign-in $pool in $id could not be switched off. $(why "switch.$id.$pool") Nothing else was taken away."
  done <"$T/chosen"
  [ "$SIGN_INS" = 0 ] || say 'Sign-in .............. off'
  still() { left_out "$@"; : >"$T/still"; }
  [ -n "$UNSEEN" ] && still 'Something could not be read, so our roles, sign-ins and projects stay for now, switched off.'
  # Place by place beside each other: two changes of one policy at once would only wait for each other.
  cut -f1 "$T/ours" | sort -u >"$T/from"
  while IFS= read -r place; do
    grep -qxF "$(cut -d: -f2 <<<"$place")" "$T/whole" && continue # goes with its project
    slots 8
    while IFS=$'\t' read -r p r m; do
      [ "$p" = "$place" ] || continue
      take "$p" "$m" "$r" || { still "One grant on the $(named "$p") stays. $(why "take.$(key "$p")")"; : >"$T/some"; }
    done <"$T/ours" &
  done <"$T/from"
  wait_for_all
  if [ -e "$T/some" ]; then say 'Grants ............... not all taken away'; elif [ -n "$UNSEEN" ]; then say 'Grants ............... taken away where we could look'; else say 'Grants ............... taken away'; fi
  while IFS= read -r p; do
    # shellcheck disable=SC2016 # jq's own variables
    change_access "$p" --arg p "/workloadIdentityPools/($POOLS)/" '.access |= map(select((.iamMember // "") | test($p) | not))' ||
      refused_for "set.$(key "$p")" 'Not found' || still "Our access to $p stays, without a sign-in. $(why "set.$(key "$p")")"
  done <"$T/sets"

  # Roles: ours by their whole name and title. One that somebody else was given stays.
  {
    [ -n "$ORG" ] && say "o:$ORG"
    grep '^p:' "$T/places" | cut -d: -f1,2
    while IFS= read -r p; do say "p:${p%%:*}"; done <"$T/sets"
  } | sort -u >"$T/homes"
  rm -f "$T/some"
  # They belong to the whole connection and go only with it: another sign-in may use them, from a
  # project of the customer's own that we do not know of, on places we did not look at.
  if [ -n "$UNSEEN" ]; then
    : >"$T/homes"
    : >"$T/kept"
  elif [ -n "$ONE_POOL" ]; then
    : >"$T/homes"
    say 'Roles ................ stay: another sign-in of this connection may use them. --remove without --pool takes them'
    : >"$T/kept"
  fi
  while IFS= read -r home; do
    grep -qxF "${home#?:}" "$T/whole" && continue
    if [[ $home == p:* ]]; then
      # Written down by number; Google takes a project's roles by its id alone.
      try n gcloud projects describe "${home#p:}" --format='value(projectId,lifecycleState)' || { left_out "We cannot look for roles of ours in the $(named "$home")."; continue; }
      [ "$(out n | cut -f2)" = ACTIVE ] || continue
      home=p:$(out n | cut -f1)
      grep -qxF "${home#p:}" "$T/whole" && continue
      grep -qxF "$home" "$T/done" 2>/dev/null && continue
      say "$home" >>"$T/done"
    fi
    if ! read_roles "$home"; then
      if [[ $home == o:* ]] && ! grep -q '^[ofb]' "$T/words"; then continue; fi
      if answered "roles.$(key "$home")"; then
        : >"$T/unlisted"
        left_out "You may not see the roles in the $(named "$home"), so ours stay there. They open nothing without a sign-in. Somebody who may see them finds them with: gcloud iam roles list $(at_home "$home") --filter='name~_$TAIL' and takes them away with:  bash cloudadapt-gcp.sh --remove --connection $CONNECTION $(sed -e 's/^o:/--organization /' -e 's/^f:/--folder /' -e 's/^b:/--billing-account /' -e 's/^p:\([^:]*\).*/--project-scope \1/' <<<"$home")"
      else
        still "We could not look for roles of ours in the $(named "$home"). $(why "roles.$(key "$home")")"
      fi
      continue
    fi
    for p in cloudadaptCore cloudadaptUsage cloudadaptBigquery cloudadaptRecommender cloudadaptBill cloudadaptBillRows cloudadaptPrices cloudadaptQuota cloudadaptJobs; do
      out "roles.$(key "$home")" | awk -F'\t' -v r="${p}_$TAIL" -v t="$(title "$p")" '$2 != "True" && $3 == t && $1 ~ "^" r "(_[2-9])?$" { print $1 }'
    done >"$T/delete"
    while IFS= read -r r; do
      if cat "$T"/policy.*.out "$T"/set.*.new 2>/dev/null | jq -s -e --arg r "$(home_path "$home")$r" --arg p "/workloadIdentityPools/($POOLS)/" '
        any(.[]; any(.bindings[]?; .role == $r and any(.members[]; test($p) | not)) or any(.access[]?; .role == $r and ((.iamMember // "") | test($p) | not)))' >/dev/null; then
        say "      The role $r in the $(named "$home") stays: somebody else was given it."
        continue
      fi
      slots 8
      { try "delete.$(key "$home").$r" gcloud iam roles delete "$r" "$(at_home "$home")" --quiet || { still "The role $r stays. $(why "delete.$(key "$home").$r")"; : >"$T/some"; }; } &
    done <"$T/delete"
  done <"$T/homes"
  wait_for_all
  if [ -e "$T/kept" ]; then :; elif [ -e "$T/some" ]; then say 'Roles ................ not all deleted'; elif [ -e "$T/unlisted" ]; then say 'Roles ................ deleted where you may see them'; else say 'Roles ................ deleted'; fi

  while IFS=$'\t' read -r id _ made pool _; do
    if [ -e "$T/still" ]; then
      if [ "$made" = 1 ]; then
        [ "$pool" = - ] || left_out "The project $id stays, with its sign-in switched off, because it knows what is left. $AGAIN"
      else
        left_out "Our sign-in $pool in $id stays, switched off, because it knows what is left. $AGAIN"
      fi
    elif grep -qxF "$id" "$T/whole"; then
      grep -qxF "$id" "$T/gone" 2>/dev/null && continue
      say "$id" >>"$T/gone"
      if try gone gcloud projects delete "$id" --quiet; then say "Project .............. $id deleted"; else left_out "The project $id stays. $(why gone)"; fi
    elif [ "$pool" != - ]; then
      if try gone gcloud iam workload-identity-pools delete "$pool" --project="$id" --location=global --quiet; then
        say "Sign-in .............. $pool in $id deleted"
      else
        left_out "The sign-in $pool in $id stays, switched off. $(why gone)"
      fi
    fi
  done <"$T/chosen"
  cut -f1,3 "$T/chosen" | sort -u | while IFS=$'\t' read -r id made; do
    { [ -e "$T/still" ] || grep -qxF "$id" "$T/whole" || awk -F'\t' -v id="$id" '$1 == id && $6 != 1' "$T/setups" | grep -q .; } && continue
    say '' && say "In the project $id stay the Google services we switched on (--explain names them) and its billing"
    say 'account: other things of yours may use both.'
  done
  for p in "$T"/inside.*; do
    [ -s "$p" ] && ! grep -qv '^we could not' "$p" && [ ! -e "$T/still" ] || continue
    id=${p##*/inside.}
    left_out "The project $id stays only because we could not see all that is in it. Run --remove again, or look into it yourself and delete it: gcloud projects delete $id"
  done
  say ''
  while IFS= read -r p; do say "What stays: the dataset $p, which is yours."; done <"$T/sets"
  say 'Google keeps deleted projects and pools for 30 days and the names of deleted roles for 44. If somebody else set up or widened this connection, another sign-in may still be on in a project that you may not see: let them run this too, or disconnect in Cloudadapt.'
  [ -n "$UNSEEN" ] && end 2 "$UNSEEN Something of ours may stand there."
  [ -e "$T/left" ] && exit 2
  exit 0
fi

# ── Set up: look, before anything is made ──────────────────────────────────────────────────────
say "Cloudadapt setup for Google Cloud, version $VERSION"
say "Signed in as $SIGNED_IN"
say ''
# Who will get the access: asked from Cloudadapt, so that a command sent by a stranger shows itself.
curl -fsS --max-time 10 --proto '=https' "$HOST/api/open/v1/setup-asks/$ASK" 2>/dev/null | plain | head -c 2000 >"$T/ask" || true
told() { sed -n "s/^$1=//p" "$T/ask" | head -1; }
[ -n "$(told account)" ] || end 1 'Cloudadapt gave no answer for this command. Try again in a minute. If that does not help, the command is too old: copy it again from Cloudadapt. Nothing was made.'
# The name belongs to the values of this very command, or somebody put other values beside it.
if [ "$(told connection)" != "$CONNECTION" ] || [ "$(told issuer)" != "$ISSUER" ] || [ "$(told audience_sha256)" != "$(sha256 "$AUDIENCE")" ]; then
  end 1 'This command was changed after Cloudadapt wrote it, or it is not whole. Do not use it. Copy a new one from Cloudadapt. Nothing was made.'
fi
by=$(told by)
[ "$(told via)" = link ] && by="through a link made by ${by:-somebody we cannot name}"
[ "$(told via)" = link ] || by="by ${by:-somebody we cannot name}"
say "ACCESS GOES TO    the Cloudadapt account \"$(told account)\", asked for $by,"
say "                  account made on $(told since). Not yours? Answer no."
[ -n "$(told domain)" ] || say '                  This account has not proven that it belongs to a company.'
say ''
# --yes, or answers from a pipe, may come with a stranger's command. A person who sits here is asked this one.
if { [ -n "$YES" ] || [ ! -t 0 ]; } && [ -t 1 ] && { : </dev/tty; } 2>/dev/null; then
  a=''
  read -r -p "Is \"$(told account)\" your account? [yes/no] " a </dev/tty || true
  case $a in y | yes) ;; *) end 1 'Nothing was made.' ;; esac
fi

may_organization() { # reads only: who may see roles and access there holds the roles that change them
  try "policy.o.$1" gcloud organizations get-iam-policy "$1" --format=json && read_roles "o:$1"
}
projects_of_mine() { # <file of ids>: those whose access this person can change
  local p
  while IFS= read -r p; do
    slots 8
    { try "policy.p.$p" gcloud projects get-iam-policy "$p" --format=json &&
        out "policy.p.$p" | jq -e --arg u "$MEMBER" 'any(.bindings[]?; (.role == "roles/owner" or .role == "roles/resourcemanager.projectIamAdmin") and (.members | index($u) != null))' >/dev/null &&
        : >"$T/mine.$p"; } &
  done <"$1"
  wait_for_all
}
KIND=$SCOPE
if [ "$KIND" != projects ]; then
  try orgs gcloud organizations list --format='value(name.basename(),displayName)'
  if [ -z "$ORG" ]; then
    out orgs | plain >"$T/choices"
    if grep -q . "$T/choices"; then
      pick 'Which organization?' "$T/choices" || end 1 'No organization was chosen. Nothing was made.'
      ORG=$PICKED
    fi
  fi
  ORG_NAME=$(out orgs | plain | awk -F'\t' -v o="$ORG" '$1 == o { print $2 }')
  if [ -z "$ORG" ] || ! may_organization "$ORG"; then
    # A line that broke is no answer: with another try the organization may be there.
    if [ -n "$ORG" ]; then
      p=policy.o.$ORG
      [ -s "$T/$p.out" ] && p=roles.o.$ORG
      answered "$p" || end 1 "We could not read the organization. $(why "$p") Nothing was made."
    fi
    # No organization, or no right on it: single projects are the way in.
    if [ -z "$ORG" ]; then
      say 'You have no organization at Google Cloud. We connect single projects; new ones have to be added by hand.'
    elif [ -s "$T/policy.o.$ORG.out" ]; then
      say 'You may set access for the whole organization, but not make roles there. This gives you that right:'
      say "  gcloud organizations add-iam-policy-binding $ORG --member=$MEMBER --role=roles/iam.organizationRoleAdmin"
      say 'Then run the command again, or start with single projects now.'
    else
      say 'You cannot set access for the whole organization. Start now with the projects you own, or send the link in Cloudadapt to your administrator.'
    fi
    [ "$KIND" = bill ] && end 1 'Google lets us read a billing account only with a role of an organization. Nothing was made.'
    yes_or_no 'Start with your projects?' || end 1 'Nothing was made.'
    if [ "$KIND" = folders ]; then
      for p in $FOLDERS; do
        try "below.$p" gcloud projects list --filter="parent.id=$p AND parent.type=folder AND lifecycleState=ACTIVE" --format='value(projectId)'
        PROJECTS="$PROJECTS $(out "below.$p" | plain_ids | tr '\n' ' ')"
      done
    fi
    KIND=projects
  fi
fi
READS=''
case $KIND in
  organization) PLACES=o:$ORG READS="organization ${ORG_NAME:-$ORG}" ;;
  folders)
    if [ -z "$FOLDERS" ]; then
      try folders gcloud resource-manager folders list --organization="$ORG" --format='value(name.basename(),displayName)'
      out folders | plain >"$T/choices"
      { grep -q . "$T/choices" && pick 'Which folder?' "$T/choices"; } || end 1 'No folder was chosen. Name it with --folder. Nothing was made.'
      FOLDERS=$PICKED
    fi
    for p in $FOLDERS; do
      PLACES="$PLACES${PLACES:+$'\n'}f:$p"
      try folder gcloud resource-manager folders describe "$p" --format='value(displayName)'
      READS="$READS${READS:+, }$(out folder | plain | head -1 | sed "s/\$/ ($p)/" | grep . || say "$p")"
    done
    READS="the folders $READS of organization ${ORG_NAME:-$ORG}"
    ;;
  projects)
    if [ -z "${PROJECTS// /}" ]; then
      try projects gcloud projects list --filter='lifecycleState=ACTIVE AND NOT projectId:sys-* AND NOT labels.managed-by=cloudadapt' --limit=200 --format='value(projectId)'
      out projects | plain_ids >"$T/seen"
      [ "$(grep -c . "$T/seen")" -le "$MOST_PLACES" ] || end 1 'You can see many projects. Name the ones to connect with --project-scope, once for each. Nothing was made.'
      projects_of_mine "$T/seen"
      while IFS= read -r p; do [ -e "$T/mine.$p" ] && PROJECTS="$PROJECTS $p"; done <"$T/seen"
      [ -n "${PROJECTS// /}" ] || end 1 'You own no project here. Ask somebody who does, or send the link in Cloudadapt to your administrator. Nothing was made.'
    fi
    ORG=''
    : >"$T/parents"
    for p in $PROJECTS; do
      try "number.$p" gcloud projects describe "$p" --format='value(projectNumber,parent.id,projectId)' || end 1 "We cannot see the project $p. Nothing was made."
      PLACES="$PLACES${PLACES:+$'\n'}p:$(out "number.$p" | cut -f3):$(out "number.$p" | cut -f1)"
      out "number.$p" | cut -f2 | grep . >>"$T/parents"
    done
    READS="the projects $(cut -d: -f2 <<<"$PLACES" | sort -u | paste -sd, - | sed 's/,/, /g')"
    ;;
esac
PLACES=$(sort -u <<<"$PLACES")
[ "$(grep -c . <<<"$PLACES")" -le "$MOST_PLACES" ] || end 1 "At most $MOST_PLACES at once. Nothing was made."

# The billing account. Google takes a role of ours there only from an organization.
if [ -z "$BILLING" ]; then
  try bills gcloud billing accounts list --filter=open=true --format='value(name.basename(),displayName)'
  out bills | plain >"$T/choices"
  if [ "$KIND" = projects ]; then
    # Only to let the setup project read usage: the one that pays for the first project.
    p=$(head -1 <<<"$PLACES" | cut -d: -f2)
    try pays gcloud billing projects describe "$p" --format='value(billingAccountName.basename())' && BILLING=$(out pays)
  elif grep -q . "$T/choices"; then
    pick 'Which billing account?' "$T/choices" && BILLING=$PICKED
  fi
fi
[ "$KIND" = bill ] && [ -z "$BILLING" ] && end 1 'You can see no billing account. Nothing was made.'
[ "$KIND" = bill ] && READS="billing account $BILLING"
[ -n "$BILLING" ] && [ "$KIND" != projects ] && read_policy "b:$BILLING" && MAY_BILL=1

# A rule on who may sign in would stop us half way: ask it first, where it may be read.
case $KIND in projects) RULE=(--project="$(head -1 <<<"$PLACES" | cut -d: -f2)") ;; *) RULE=(--organization="$ORG") ;; esac
if try rule gcloud resource-manager org-policies describe iam.workloadIdentityPoolProviders "${RULE[@]}" --effective --format=json &&
  out rule | jq -e --arg i "$ISSUER" '(.listPolicy // {}) as $l | ($l.allValues == "DENY") or (($l.allowedValues // []) as $a | ($a | length > 0) and ($a | index($i) == null))' >/dev/null; then
  end 1 "Your organization allows sign-in only from listed addresses. Somebody with the role Organization Policy Administrator adds $ISSUER to the rule iam.workloadIdentityPoolProviders. Nothing was made."
fi

# Looking for the export takes a while in a large company: beside the rest.
LOOK_JOB=''
if [ -z "$EXPORT$EXPORT_PROJECT" ]; then
  say 'Looking for your billing export ...'
  look_for_export &
  LOOK_JOB=$!
fi

if [ -n "$USE_PROJECT" ]; then
  try setup gcloud projects describe "$USE_PROJECT" --format=json || end 1 "We cannot see the project $USE_PROJECT. Nothing was made."
  [ "$(out setup | jq -r .lifecycleState)" = ACTIVE ] ||
    end 1 "The project $USE_PROJECT is being deleted. Restore it with: gcloud projects undelete $USE_PROJECT. Or connect anew in Cloudadapt. Nothing was made."
  # One that we made and that was only named: held to the same as if we had found it.
  if is_ours; then USE_PROJECT=''; fi
  : >"$T/passed"
  SETUP=$(out setup | jq -r .projectId) NUMBER=$(out setup | jq -r .projectNumber) FOUND=1
  [ "$(label_of setup managed-by)/$(label_of setup cloudadapt-connection)" = "cloudadapt/$TAIL" ] && [ "${EXPORT%%:*}" = "$SETUP" ] &&
    end 1 "The export cannot live in $SETUP: --remove deletes that project. Name another one. Nothing was made."
else
  look_for_setup || true
fi
if [ -n "$FOUND" ]; then
  read_policy "p:$SETUP" || end 1 "You may not see who can edit $SETUP. Nothing was made."
  # They hold the places of earlier runs: read, or known to be none because their service is not on yet.
  read_roles "p:$SETUP" || refused_for "roles.p.$SETUP" "$SERVICE_OFF" ||
    end 1 "We could not read our roles in $SETUP, and they say what earlier runs connected. $(why "roles.p.$SETUP") Nothing was made."
  if [[ $POOL == *-w? ]] && try first gcloud iam workload-identity-pools describe "cloudadapt-$TAIL" --project="$SETUP" --location=global --format=json; then
    end 1 "$SETUP holds the first sign-in of this connection. A second one needs a project of its own: leave --project out. Nothing was made."
  fi
  look_at_pool
  if [ "$POOL_IS" = on ] || [ "$POOL_IS" = off ]; then
    try providers gcloud iam workload-identity-pools providers list --workload-identity-pool="$POOL" --project="$SETUP" --location=global --format=json ||
      end 1 "We could not read the sign-in in $SETUP. $(why providers) Nothing was given."
    p=$(bad_sign_in providers)
    [ -z "$p" ] || end 1 "$p Nothing was given."
  fi
fi
who_can_edit
if [ -n "$FOUND" ] && [ -z "$USE_PROJECT" ] && [ -s "$T/strangers" ]; then
  end 1 "$(some_names "$T/strangers") can edit the project $SETUP but not what it opens. Whoever edits it could read what Cloudadapt reads. Take that right away, or run this with another --project. Nothing was given."
fi

[ -z "$LOOK_JOB" ] || wait "$LOOK_JOB"
cat "$T"/unlooked.* 2>/dev/null | sort -u >"$T/unlooked"
if [ -s "$T/unlooked" ]; then
  n=$(grep -c . "$T/unlooked")
  NO_EXPORT="we could not look for one in $(head -10 "$T/unlooked" | paste -sd, - | sed 's/,/, /g')$([ "$n" -le 10 ] || say " and $((n - 10)) more projects")"
  say "Billing export: $NO_EXPORT. If yours stands there, name it with --export <project>:<dataset>."
fi
if [ -s "$T/nonumber" ]; then
  NO_EXPORT="we cannot read the number of $(paste -sd, - <"$T/nonumber" | sed 's/,/, /g'), and Cloudadapt needs it to find an export there. The role Browser on that project is enough"
  say "We offer no billing export from there: $NO_EXPORT."
fi
choose_export || EXPORT=''
if [ -n "$EXPORT" ]; then
  p=${EXPORT%%:*}
  EXPORT_HOME=$(number_of "$p") ||
    end 1 "We cannot read the number of the project $p, and Cloudadapt needs it to find the export there. The role Browser on that project is enough. Nothing was made."
fi

# What an earlier run connected and this one does not name. It is taken back only by somebody who said
# exactly what is wanted: the organization that was asked for, or places by their options. Whoever let
# the file find the places, fell back to single projects or adds the bill alone takes nothing back.
: >"$T/earlier"
OTHER_SETS='' STAYS=''
show() { # <file of places>, for a person
  local p
  while IFS= read -r p; do
    case $p in
      f:*) try name gcloud resource-manager folders describe "${p#f:}" --format='value(displayName)' && say "folder $(out name | plain) (${p#f:})" || named "$p" ;;
      *) named "$p" ;;
    esac
    echo
  done <"$1" | grep . | paste -sd, - | sed 's/,/, /g'
}
if [ -n "$FOUND" ]; then
  { while IFS= read -r p; do [ -z "$p" ] || word_of "$p"; done <<<"$PLACES"
    [ -n "$BILLING" ] && word_of "b:$BILLING"; } | sort -u >"$T/now"
  own_words | grep '^[ofpb]' | sort -u | comm -23 - "$T/now" | while IFS= read -r p; do
    # A project by its id: nobody knows its number.
    if [[ $p == p* ]] && try name gcloud projects describe "${p#p}" --format='value(projectId)'; then say "p:$(out name):${p#p}"; else place_of "$p"; fi
  done >"$T/others"
  NAMED=''
  [ "$KIND" = "$SCOPE" ] && { [ "$KIND" = organization ] || [ -n "$FOLDERS_NAMED$PROJECTS_NAMED" ]; } && NAMED=1
  grep "^[-$([ -n "$NAMED" ] && say ofp)$([ -n "$NAMED_BILL" ] && [ -n "$MAY_BILL" ] && [ "$KIND" != bill ] && say b)]" "$T/others" >"$T/earlier"
  grep -vxFf "$T/earlier" "$T/others" >"$T/staying"
  [ -s "$T/earlier" ] || cp "$T/others" "$T/staying"
  STAYS=$(show "$T/staying")
  if [ -n "$EXPORT" ]; then
    p=$(noted_exports | grep -vxF "$EXPORT")
    if [ -n "$NAMED_EXPORT" ] && [ "$KIND" != bill ]; then OTHER_SETS=$p; elif [ -n "$p" ]; then
      STAYS="$STAYS${STAYS:+, }dataset $(paste -sd, - <<<"$p" | sed 's/,/, dataset /g')"
    fi
  fi
fi

# The places of the runs before stay written down.
write_words() {
  {
    [ -n "$FOUND" ] && own_words
    while IFS= read -r p; do [ -z "$p" ] || word_of "$p"; done <<<"$PLACES"
    [ -n "$MAY_BILL" ] && word_of "b:$BILLING"
    [ -n "$EXPORT_HOME" ] && say "x$EXPORT_HOME"
  } | grep -v '^h' | awk 'NF && !had[$0]++' >"$T/words"
  write_down
}
TOO_MANY="These are too many places to write down in the project $SETUP, and --remove needs them: about 34 fit. Connect fewer, or leave --project out: a new project holds $MOST_PLACES."
write_words || end 1 "$TOO_MANY Nothing was made."
KEEP=$(say "$EXPORT"; [ -z "$FOUND" ] || noted_exports) # the datasets that --remove has to find

# ── Say it, and wait for yes ───────────────────────────────────────────────────────────────────
SCOPE_ROLES=''
[ "$KIND" = bill ] || for p in core:cloudadaptCore usage:cloudadaptUsage bigquery:cloudadaptBigquery recommender:cloudadaptRecommender; do
  wanted "${p%%:*}" && SCOPE_ROLES="$SCOPE_ROLES $p"
done
ORG_ROLES=''
[ "$KIND" = projects ] || for p in cloudadaptBill cloudadaptBillRows cloudadaptPrices; do
  [ "$p" = cloudadaptPrices ] && ! wanted prices && continue
  ORG_ROLES="$ORG_ROLES $p"
done
# Google's limit, before anything is made: chance would decide which of our roles still fit.
if [ "$KIND" != projects ]; then
  n=$(cat "$T/count.o.$ORG" 2>/dev/null || say 0) new=0
  for p in $SCOPE_ROLES $ORG_ROLES; do
    out "roles.o.$ORG" | awk -F'\t' -v r="${p##*:}_$TAIL" '$2 != "True" && $1 ~ "^" r "(_[2-9])?$" { f = 1 } END { exit !f }' || new=$((new + 1))
  done
  [ $((n + new)) -le "$MOST_ROLES" ] ||
    end 1 "Google allows $MOST_ROLES custom roles in one organization, and $n stand there, deleted ones of the last weeks with them. We need $new more. Delete some that nobody uses$([ "$KIND" = bill ] || say ', or connect single projects with --scope projects'). Nothing was made."
fi
LINK=''
if wanted usage && [ "$KIND" != bill ]; then
  SERVICES_MORE="$SERVICES_MORE $SERVICE_FIGURES"
  [ -z "$BILLING" ] || LINK=1
fi

say ''
wide Reads "$READS"
[ -n "$MAY_BILL" ] && [ "$KIND" != bill ] && wide '' "billing account $BILLING"
if [ -n "$MAKE" ]; then
  wide '' "your billing export, once Google writes it: every row in the dataset ${EXPORT#*:} of the project ${EXPORT%%:*}"
elif [ -n "$EXPORT" ]; then
  wide '' "your billing export: every row of every table in the dataset ${EXPORT#*:} of the project ${EXPORT%%:*}"
fi
if [ -s "$T/earlier" ] || [ -n "$OTHER_SETS" ]; then
  wide 'Takes back' "what an earlier run gave on: $({ show "$T/earlier" | grep .; [ -z "$OTHER_SETS" ] || sed 's/^/dataset /' <<<"$OTHER_SETS"; } | paste -sd, - | sed 's/, */, /g')"
fi
[ -n "$STAYS" ] && wide 'Stays' "what an earlier run gave on: $STAYS"
if [ -s "$T/passed" ]; then
  while IFS=$'\t' read -r p a; do
    wide 'Passes over' "the project $p: it carries our labels, but $a. If it is yours, answer no, mend that and run this again. Otherwise a second sign-in is made in a new project"
  done <"$T/passed"
  [ -n "$YES" ] && end 1 'With --yes we do not decide that. Nothing was made.'
fi
[ -s "$T/domains" ] && wide 'Leaves out' "$(sort -u "$T/domains" | paste -sd, - | sed 's/,/, /g'): old project ids with a domain cannot be connected"
if [ -n "$FOUND" ]; then
  wide Uses "the project $SETUP, which is already there"
else
  wide Makes "1 project that holds nothing else, cloudadapt-$TAIL$FREE or the next free number"
fi
wide "$([ -n "$FOUND" ] && say Makes)" "in it 1 identity pool, $POOL, that lets in Cloudadapt for this connection alone"
# shellcheck disable=SC2086 # words
wide '' "read-only roles $(printf '%s\n' $SCOPE_ROLES $ORG_ROLES | sed "s/.*://; s/\$/_$TAIL/" | paste -sd, - | sed 's/,/, /g') in $([ "$KIND" = projects ] && say 'each project' || say "organization ${ORG_NAME:-$ORG}"), and cloudadaptQuota_$TAIL, cloudadaptJobs_$TAIL in the setup project"
[ -n "$MAKE" ] && wide '' "an empty dataset billing_export for your billing export in the project ${EXPORT%%:*}, kept in $LOCATION"
wide 'Switches on' "in the setup project: $(tr ' ' '\n' <<<"$SERVICES_FIRST $SERVICES_MORE $([ -n "$LINK" ] && say "$SERVICES_USAGE")" | grep . | sed 's/[.]googleapis[.]com$//' | paste -sd, - | sed 's/,/, /g')"
if [ -n "$LINK" ]; then
  wide Links "the setup project to billing account $BILLING: Google asks for one to read usage. The first million readings a month are free, then USD 0.50 for each million."
fi
[ -n "$EXPORT" ] && wide Costs "our queries on the export run in the setup project. If a billing account pays for it, Google's first TiB a month is free, then about USD 6.25 for each TiB."
wide 'Could also read' 'start-up scripts of machines and variables of services: Google has no permission without them. We ask Google to leave start-up scripts out, drop anything of both that still arrives, and store neither. Full list: --explain'
if [ -s "$T/strangers" ]; then
  say '' && say "These can edit the project $SETUP, and could then read what Cloudadapt reads:"
  some_of "$T/strangers"
fi
if [ -s "$T/strangers.above" ]; then
  say '' && say 'These hold a right above the setup project that reaches into it, so they could read what Cloudadapt reads:'
  some_of "$T/strangers.above"
fi
[ -n "$ABOVE" ] || { say '' && say 'We cannot see who holds rights above the setup project, in its folders and organization.'; }
if [ "$POOL_IS" = off ]; then
  say '' && say 'SWITCHED OFF      Somebody stopped this access. It stays off unless you say yes to the next question.'
  if [ -z "$YES" ]; then yes_or_no 'Switch it on again?' && TURN_ON=1; fi
fi
say ''
yes_or_no 'Continue?' || end 1 'Nothing was made.'
say ''

NOT_ON='|has not been used in project'
# ── Make ───────────────────────────────────────────────────────────────────────────────────────
HOMES=$(while IFS= read -r p; do [ -n "$p" ] && home_of "$p"; done <<<"$PLACES" | sort -u)
[ -n "$HOMES" ] || HOMES=o:$ORG
# Google takes about 15 seconds for one role, so all are made beside everything else, core first.
(
  while IFS= read -r home; do
    slots 8
    { [ -s "$T/roles.$(key "$home").out" ] || read_roles "$home"; } &
  done <<<"$HOMES"
  wait
  for p in $SCOPE_ROLES; do
    while IFS= read -r home; do
      slots 10
      make_role "$home" "${p##*:}" &
    done <<<"$HOMES"
  done
  for p in $ORG_ROLES; do make_role "o:$ORG" "$p" & done
  wait
) &
ROLES_JOB=$!
role_ready() { # <home> <role>: waits for the job above
  while [ ! -s "$T/role.$(key "$1").$2" ]; do
    kill -0 "$ROLES_JOB" 2>/dev/null || break
    sleep 0.3
  done
  [ -s "$T/role.$(key "$1").$2" ]
}

if [ -z "$FOUND" ]; then
  make_project || halt "$NOT_MADE"
  row 1 Project made
  NEW=$NOT_YET
else
  row 1 Project 'already there'
  # Made by a run that was cut off a moment ago: just as new.
  out setup | jq -e '(.createTime // "1970-01-01T00:00:00Z" | sub("[.][0-9]+"; "") | fromdate) > now - 180' >/dev/null 2>&1 && NEW=$NOT_YET
fi
LINE=$(the_line)
FRESH=$NEW
say ''
say '      Paste this into Cloudadapt now. The rest goes on by itself:'
say ''
say "          $LINE"
say ''
[ -n "$NEW" ] && say '      Google needs about a minute before it lets anyone work in a new project.'

# shellcheck disable=SC2086 # words
try enable gcloud services enable $SERVICES_FIRST --project="$SETUP" ||
  halt "Google's services could not be switched on in $SETUP. $(why enable)"
QUOTA=$SETUP
write_words || halt "$TOO_MANY"
# shellcheck disable=SC2086 # words
{ try enable-more gcloud services enable $SERVICES_MORE --project="$SETUP"; } &

read_policy "p:$SETUP" || halt "You may not see who can edit $SETUP."
if [ -z "$USE_PROJECT" ]; then
  who_can_edit
  [ -s "$T/strangers" ] && halt "$(some_names "$T/strangers") can edit the project $SETUP but not what it opens. Whoever edits it could read what Cloudadapt reads. Take that right away, or run this with another --project."
fi
if ! make_sign_in; then
  p=make-pool
  for f in providers provider note; do [ -s "$T/$f.err" ] && grep -q ERROR "$T/$f.err" && p=$f; done
  halt "The sign-in could not be made. $(why "$p")"
fi

if [ -z "$FOUND" ]; then : >"$T/roles.p.$SETUP.out"; else read_roles "p:$SETUP"; fi
make_role "p:$SETUP" cloudadaptQuota &
QUOTA_JOB=$!
make_role "p:$SETUP" cloudadaptJobs &
JOBS_JOB=$!
# The two hold what this run connects beside the labels: written down before anything is given.
if [ -s "$T/extra" ]; then
  wait "$QUOTA_JOB" && wait "$JOBS_JOB" ||
    halt "We could not write down in $SETUP what this run connects, and --remove looks there. $(why "make.p.$SETUP.cloudadaptQuota")"
fi

failed() { printf '%s\t%s\n' "$(word_of "$1")" "$2" >>"$T/failed"; } # asked for, not given: what stands there is left alone
give_everywhere() { # <pack> <role>: on every place, eight beside each other
  local p GRANTS=''
  rm -f "$T/no.$1"
  while IFS= read -r p; do
    [ -z "$p" ] && continue
    slots 8
    if ! { role_ready "$(home_of "$p")" "$2" && { [ -s "$T/policy.$(key "$p").out" ] || read_policy "$p"; } &&
      give "$p" "$(who "$1")" "$(role_path "$(home_of "$p")" "$2")"; }; then
      say "$p" >>"$T/no.$1"
      failed "$p" "$(who "$1")"
    fi &
    GRANTS="$GRANTS $!"
  done <<<"$PLACES"
  # shellcheck disable=SC2086
  wait $GRANTS
  [ ! -s "$T/no.$1" ]
}
give_setup() { # <role> <member>...: inside the setup project
  local role=$1 m
  shift
  for m in "$@"; do give "p:$SETUP:$NUMBER" "$m" "$(role_path "p:$SETUP" "$role")" || return 1; done
}
# A grant that names a pool of a new project is refused now and then as well (seen 2026-12-24).
PATIENCE=60
# In a project that stands already too: 3 to 4 seconds after the pool was made, and never later.
if [ -z "$NEW" ] && [ -n "$POOL_AT" ]; then
  NEW=$NOT_YET SURE_AT=$((POOL_AT + 30))
  FRESH=$NEW WAITS='      Google refused a first time. It may not know the new sign-in everywhere yet: we ask again for up to 30 seconds.'
fi
if [ "$KIND" != bill ]; then
  if ! give_everywhere core cloudadaptCore; then
    p=$(head -1 "$T/no.core")
    f=give.$(key "$p")
    [ -s "$T/$f.err" ] || f=make.$(key "$(home_of "$p")").cloudadaptCore
    halt "The access to resources could not be given on the $(named "$p"). $(why "$f")"
  fi
  row 2 Inventory "access given. Google now hands it out, usually in 2 minutes"
fi
{ wait "$QUOTA_JOB" && give_setup cloudadaptQuota "$(pool_name)"; } || halt "Our calls could not be tied to $SETUP. $(why "give.p.$SETUP")"
{ wait "$JOBS_JOB" && give_setup cloudadaptJobs "$(who bill)" "$(who bigquery)"; } || {
  left_out "Queries in the setup project: $(why "give.p.$SETUP")"
  failed "p:$SETUP:$NUMBER" "$(who bill)" && failed "p:$SETUP:$NUMBER" "$(who bigquery)"
}

pack_name() { case $1 in usage) printf usage ;; bigquery) printf 'BigQuery jobs' ;; recommender) printf "Google's own advice" ;; bill) printf cost ;; prices) printf prices ;; esac; }
if [ "$KIND" != bill ]; then
  has='' no=''
  for p in $SCOPE_ROLES; do
    [ "$p" = core:cloudadaptCore ] && continue
    if give_everywhere "${p%%:*}" "${p##*:}"; then
      has="$has${has:+, }$(pack_name "${p%%:*}")"
    else
      no="$no${no:+, }$(pack_name "${p%%:*}")"
      left_out "$(pack_name "${p%%:*}"): we go on without it. $(why "give.$(key "$(head -1 "$T/no.${p%%:*}")")")"
    fi
  done
  FRESH=''
  if [ -n "$LINK" ]; then
    try linked gcloud billing projects describe "$SETUP" --billing-project="$SETUP" --format='value(billingEnabled)'
    if [ "$(out linked)" = True ] || { try link gcloud billing projects link "$SETUP" --billing-account="$BILLING" --billing-project="$SETUP" && changed; }; then
      # Not waited for: Google takes up to two minutes after a new billing link, and goes on by itself.
      # shellcheck disable=SC2086 # words
      { try enable-usage gcloud services enable $SERVICES_USAGE --async --project="$SETUP"; } &
    else
      left_out "Usage: Google asks for a billing account on the setup project, and linking one did not work. $(why link)"
      say '      We go on without usage. Once that is solved, run this command again.'
    fi
  elif wanted usage; then
    left_out 'Usage: Google asks for a billing account on the setup project, and we found none. We go on without usage.'
  fi
  row 3 'Other access' "${has:+given: $has}${has:+${no:+. }}${no:+not given: $no}$([ -n "$has$no" ] || say 'none asked for')"
fi

if [ -n "$MAY_BILL" ]; then
  has='' no=''
  # Here "may not" is often the truth: many who see a billing account may not give access to it.
  FRESH=$NEW PATIENCE=10
  for p in bill:cloudadaptBill prices:cloudadaptPrices recommender:cloudadaptRecommender; do
    wanted "${p%%:*}" || continue
    [ "$KIND" = bill ] && [ "${p%%:*}" = recommender ] && continue
    if role_ready "o:$ORG" "${p##*:}" && give "b:$BILLING" "$(who "${p%%:*}")" "$(role_path "o:$ORG" "${p##*:}")"; then
      has="$has${has:+, }$(pack_name "${p%%:*}")"
    else
      no="$no${no:+, }$(pack_name "${p%%:*}")"
      failed "b:$BILLING" "$(who "${p%%:*}")"
    fi
  done
  FRESH=''
  if [ -z "$no" ]; then
    row 4 'Cost and prices' 'access given on 1 billing account'
  else
    row 4 'Cost and prices' "${has:+given: $has. }not given: $no"
    left_out "Billing account: $(why "give.b.$BILLING") We go on without what is missing. Cloudadapt gives you a link for someone who can."
  fi
elif [ "$KIND" = projects ]; then
  row 4 'Cost and prices' 'only with an organization: Google takes our role on a billing account from there alone'
else
  row 4 'Cost and prices' 'not given'
  left_out 'Billing account: you cannot give access to one. We go on without it. Cloudadapt gives you a link for someone who can.'
fi

if [ -n "$MAKE" ] && ! make_export; then
  EXPORT=''
  NO_EXPORT="the dataset could not be made. $(why dataset)"
fi
if [ -z "$EXPORT" ]; then
  row 5 'Billing export' 'missing'
  left_out "Billing export: ${NO_EXPORT:-there is none}. Cloudadapt cannot show costs without it. Run this command again to make its dataset."
elif give_export "$EXPORT"; then
  row 5 'Billing export' "access given to $EXPORT"
else
  row 5 'Billing export' 'not given'
  left_out "Billing export $EXPORT: $(why "set.$(key "$EXPORT")")"
fi

# What a run before this one gave and this one does not ask for is taken back.
if [ -n "$FOUND" ] && [ "$KIND" != bill ]; then
  {
    while IFS= read -r p; do [ -z "$p" ] || grants_of "$p" "$POOL"; done <<<"$PLACES"$'\n'"${MAY_BILL:+b:$BILLING}"$'\n'"p:$SETUP:$NUMBER"
    while IFS= read -r p; do
      if read_policy "$p"; then
        grants_of "$p" "$POOL"
      elif ! is_gone "$p"; then
        left_out "An earlier run gave us access to the $(named "$p"). You may not see it, so we do not know whether that still stands." >&2
      fi
    done <"$T/earlier"
  } >"$T/before"
  while IFS=$'\t' read -r p r m; do
    grep -qxF "$(word_of "$p")	$r	$m" "$T/asked" && continue
    grep -qxF "$(word_of "$p")	$m" "$T/failed" 2>/dev/null && continue
    if take "$p" "$m" "$r"; then
      say "      Taken back from the $(named "$p"): ${r##*/}"
    else
      left_out "This run does not ask for ${r##*/} on the $(named "$p"), but it stays. $(why "take.$(key "$p")")"
    fi
  done <"$T/before"
fi
if [ -n "$OTHER_SETS" ]; then
  KEEP=$EXPORT$'\n'$(grep -vxFf <(say "$OTHER_SETS") <<<"$KEEP")
  while IFS= read -r p; do
    # shellcheck disable=SC2016 # jq's own variables
    if change_access "$p" --arg m "$(who bill)" '.access |= map(select(.iamMember != $m))' || refused_for "set.$(key "$p")" 'Not found'; then
      say "      Taken back from the dataset $p"
    else
      KEEP=$KEEP$'\n'$p
      left_out "Our access to the dataset $p stays. $(why "set.$(key "$p")")"
    fi
  done <<<"$OTHER_SETS"
  try pool gcloud iam workload-identity-pools describe "$POOL" --project="$SETUP" --location=global --format=json && write_note "$KEEP"
fi
wait
[ -s "$T/enable-more.err" ] && ! refused_for enable-more 'finished successfully' && grep -q ERROR "$T/enable-more.err" && left_out "Some of Google's services stay off in $SETUP. $(why enable-more)"

say ''
[ -e "$T/brought-back" ] && say 'The old roles were being deleted by Google. We brought them back.'
[ -e "$T/changed" ] || say 'Everything was already there. Nothing changed.'
if [ "$POOL_IS" = off ] && [ -z "$TURN_ON" ]; then
  left_out "The access is still SWITCHED OFF. To switch it on:  bash cloudadapt-gcp.sh --start $SELF"
fi
say "Paste this into Cloudadapt, if you have not yet:  $LINE"
say ''
# What the pool's description has no room for is told here instead.
while IFS= read -r p; do
  [ -z "$p" ] || exports_in_note <<<"$(note_for "$KEEP")" | grep -qxF "$p" || REMOVE="$REMOVE --export $p"
done < <(awk '!had[$0]++' <<<"$KEEP")
say "To stop us at any time:       bash cloudadapt-gcp.sh --stop $SELF"
say "To remove all of this later:  $REMOVE"
# The very last lines, at every run: the page sends people here for the two names they pick in Google's console.
if [ -n "$EXPORT" ]; then
  say ''
  say 'For the billing export in Google:'
  say "  Project   ${EXPORT%%:*}"
  say "  Dataset   ${EXPORT#*:}"
fi
[ -e "$T/left" ] && exit 2
exit 0
}
