defmodule Trigger.WorkerDeployment do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Trigger.PrismaDateTime, autogenerate: {Trigger.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          content_hash: String.t(),
          friendly_id: String.t(),
          short_code: String.t(),
          version: String.t(),
          runtime: String.t() | nil,
          runtime_version: String.t() | nil,
          cli_version: String.t() | nil,
          image_reference: String.t() | nil,
          image_platform: String.t(),
          template_key: String.t() | nil,
          index_object_key: String.t() | nil,
          index_sha256: String.t() | nil,
          index_format_version: integer() | nil,
          external_build_data: map() | list() | String.t() | number() | boolean() | nil,
          build_server_metadata: map() | list() | String.t() | number() | boolean() | nil,
          build_env_vars: map() | list() | String.t() | number() | boolean() | nil,
          sync_skipped_env_vars: [String.t()],
          status: atom(),
          type: atom(),
          triggered_via: String.t() | nil,
          commit_sha: String.t() | nil,
          external_id: String.t() | nil,
          initiated_by_credential: atom() | nil,
          started_at: DateTime.t() | nil,
          installed_at: DateTime.t() | nil,
          built_at: DateTime.t() | nil,
          deployed_at: DateTime.t() | nil,
          failed_at: DateTime.t() | nil,
          error_data: map() | list() | String.t() | number() | boolean() | nil,
          canceled_at: DateTime.t() | nil,
          canceled_reason: String.t() | nil,
          superseded_by_id: String.t() | nil,
          git: map() | list() | String.t() | number() | boolean() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          project: Trigger.Project.t() | nil,
          environment: Trigger.RuntimeEnvironment.t() | nil,
          worker: Trigger.BackgroundWorker.t() | nil,
          triggered_by: Trigger.User.t() | nil,
          promotions: [Trigger.WorkerDeploymentPromotion.t()],
          machines: [Trigger.WorkerDeploymentMachine.t()],
          alerts: [Trigger.ProjectAlert.t()],
          worker_instance: [Trigger.WorkerInstance.t()],
          integration_deployments: [Trigger.IntegrationDeployment.t()]
        }

  schema "WorkerDeployment" do
    field(:id, :string, primary_key: true)
    field(:content_hash, :string, source: :contentHash)
    field(:friendly_id, :string, source: :friendlyId)
    field(:short_code, :string, source: :shortCode)
    field(:version, :string)
    field(:runtime, :string)
    field(:runtime_version, :string, source: :runtimeVersion)
    # CLI version that initiated the deploy, stamped at initialization or worker upload
    field(:cli_version, :string, source: :cliVersion)
    field(:image_reference, :string, source: :imageReference)
    field(:image_platform, :string, default: "linux/amd64", source: :imagePlatform)
    # Key of the microVM template prebuilt from this deployment's image, set when the builder succeeds
    field(:template_key, :string, source: :templateKey)
    # Object key of the full index snapshot in the deployment index store. Set only after the upload succeeds.
    field(:index_object_key, :string, source: :indexObjectKey)
    # sha256 hex of the snapshot's uncompressed JSON
    field(:index_sha256, :string, source: :indexSha256)
    field(:index_format_version, :integer, source: :indexFormatVersion)
    field(:external_build_data, Trigger.PrismaJson, source: :externalBuildData)
    field(:build_server_metadata, Trigger.PrismaJson, source: :buildServerMetadata)
    # Encrypted build-time env vars for pre-bundled (fromBundle) deploys, as an
    # EncryptedSecretValue envelope. Kept for the redeploy window, then cleared by a sweep.
    field(:build_env_vars, Trigger.PrismaJson, source: :buildEnvVars)
    # Names a variable sync in this deploy did not write, because builds cannot read them
    field(:sync_skipped_env_vars, {:array, :string}, source: :syncSkippedEnvVars)
    field(:status, Ecto.Enum, values: [:PENDING, :INSTALLING, :BUILDING, :DEPLOYING, :DEPLOYED, :FAILED, :CANCELED, :TIMED_OUT], default: :PENDING)
    field(:type, Ecto.Enum, values: [:MANAGED, :UNMANAGED, :V1], default: :V1)
    field(:triggered_via, :string, source: :triggeredVia)
    field(:commit_sha, :string, source: :commitSHA)
    field(:external_id, :string, source: :externalId)
    # The kind of credential that started the deployment. Null when unknown.
    field(:initiated_by_credential, Ecto.Enum, values: [:ROOT_API_KEY, :SCOPED_API_KEY, :PERSONAL_ACCESS_TOKEN, :ORGANIZATION_ACCESS_TOKEN, :TRUSTED_PUBLISHING], source: :initiatedByCredential)
    field(:started_at, Trigger.PrismaDateTime, source: :startedAt)
    field(:installed_at, Trigger.PrismaDateTime, source: :installedAt)
    field(:built_at, Trigger.PrismaDateTime, source: :builtAt)
    field(:deployed_at, Trigger.PrismaDateTime, source: :deployedAt)
    field(:failed_at, Trigger.PrismaDateTime, source: :failedAt)
    field(:error_data, Trigger.PrismaJson, source: :errorData)
    field(:canceled_at, Trigger.PrismaDateTime, source: :canceledAt)
    field(:canceled_reason, :string, source: :canceledReason)
    # The newer GitHub build that superseded this one while it was still queued
    field(:superseded_by_id, :string, source: :supersededById)
    field(:git, Trigger.PrismaJson)
    field(:project_id, :string, source: :projectId)
    field(:environment_id, :string, source: :environmentId)
    field(:worker_id, :string, source: :workerId)
    field(:triggered_by_id, :string, source: :triggeredById)
    belongs_to(:project, Trigger.Project, foreign_key: :project_id, define_field: false, type: :string)
    belongs_to(:environment, Trigger.RuntimeEnvironment, foreign_key: :environment_id, define_field: false, type: :string)
    belongs_to(:worker, Trigger.BackgroundWorker, foreign_key: :worker_id, define_field: false, type: :string)
    belongs_to(:triggered_by, Trigger.User, foreign_key: :triggered_by_id, define_field: false, type: :string)
    has_many(:promotions, Trigger.WorkerDeploymentPromotion, foreign_key: :deployment_id, references: :id)
    has_many(:machines, Trigger.WorkerDeploymentMachine, foreign_key: :deployment_id, references: :id)
    has_many(:alerts, Trigger.ProjectAlert, foreign_key: :worker_deployment_id, references: :id)
    has_many(:worker_instance, Trigger.WorkerInstance, foreign_key: :deployment_id, references: :id)
    has_many(:integration_deployments, Trigger.IntegrationDeployment, foreign_key: :deployment_id, references: :id)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end