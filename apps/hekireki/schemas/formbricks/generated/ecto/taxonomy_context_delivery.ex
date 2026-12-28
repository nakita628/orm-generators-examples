defmodule Formbricks.TaxonomyContextDelivery do
  @moduledoc """
  Durable delivery metadata, owned by the dataset. Failure never pauses classification.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          feedback_directory_id: String.t(),
          desired_version: integer(),
          desired_graph_id: String.t(),
          desired_graph_revision: integer(),
          applied_version: integer(),
          applied_graph_id: String.t() | nil,
          applied_graph_revision: integer() | nil,
          applied_content_hash: String.t() | nil,
          attempts: integer(),
          next_attempt_at: DateTime.t(),
          lease_token: String.t() | nil,
          lease_expires_at: DateTime.t() | nil,
          correlation_id: String.t(),
          last_failure_category: String.t() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          feedback_directory: Formbricks.FeedbackDirectory.t() | nil
        }

  schema "TaxonomyContextDelivery" do
    field(:desired_version, :integer, default: 1, source: :desiredVersion)
    field(:desired_graph_id, :string, source: :desiredGraphId)
    field(:desired_graph_revision, :integer, source: :desiredGraphRevision)
    field(:applied_version, :integer, default: 0, source: :appliedVersion)
    field(:applied_graph_id, :string, source: :appliedGraphId)
    field(:applied_graph_revision, :integer, source: :appliedGraphRevision)
    field(:applied_content_hash, :string, source: :appliedContentHash)
    field(:attempts, :integer, default: 0)
    field(:next_attempt_at, Formbricks.PrismaDateTime, autogenerate: true, source: :nextAttemptAt)
    field(:lease_token, :string, source: :leaseToken)
    field(:lease_expires_at, Formbricks.PrismaDateTime, source: :leaseExpiresAt)
    field(:correlation_id, :string, read_after_writes: true, source: :correlationId)
    field(:last_failure_category, :string, source: :lastFailureCategory)
    field(:feedback_directory_id, :string, primary_key: true, source: :feedbackDirectoryId)
    belongs_to(:feedback_directory, Formbricks.FeedbackDirectory, foreign_key: :feedback_directory_id, define_field: false, type: :string)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end