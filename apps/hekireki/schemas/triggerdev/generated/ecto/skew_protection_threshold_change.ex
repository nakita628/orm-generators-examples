defmodule Trigger.SkewProtectionThresholdChange do
  @moduledoc """
  One row per change to a skew protection threshold (the environment's, or one task's): set,
  moved or cleared. Written in the same transaction as the change. Read by the Deployments
  History popover.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Trigger.PrismaDateTime, autogenerate: {Trigger.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          task_identifier: String.t() | nil,
          kind: String.t(),
          version: String.t(),
          current_version: String.t() | nil,
          source: String.t(),
          user_id: String.t() | nil,
          api_key_name: String.t() | nil,
          inserted_at: DateTime.t(),
          environment: Trigger.RuntimeEnvironment.t() | nil
        }

  schema "SkewProtectionThresholdChange" do
    field(:id, :string, primary_key: true)
    # The task whose threshold changed. Null for the environment's threshold.
    field(:task_identifier, :string, source: :taskIdentifier)
    # "set" | "cleared" | "cleared-by-rollback"
    field(:kind, :string)
    # The threshold version the row is about (for a clear, the version that was cleared).
    field(:version, :string)
    # The current deployment's version when the change was made.
    field(:current_version, :string, source: :currentVersion)
    # "dashboard" | "api" | "rollback" | "migrated"
    field(:source, :string)
    field(:user_id, :string, source: :userId)
    field(:api_key_name, :string, source: :apiKeyName)
    field(:environment_id, :string, source: :environmentId)
    belongs_to(:environment, Trigger.RuntimeEnvironment, foreign_key: :environment_id, define_field: false, type: :string)
    timestamps(inserted_at_source: :createdAt, updated_at: false)
  end
end