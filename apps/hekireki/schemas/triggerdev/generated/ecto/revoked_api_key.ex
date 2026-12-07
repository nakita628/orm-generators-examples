defmodule Trigger.RevokedApiKey do
  @moduledoc """
  Records of previously-valid API keys that are still accepted for authentication
  during a grace window after rotation. Extend or end the grace period by updating `expiresAt`.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Trigger.PrismaDateTime, autogenerate: {Trigger.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          api_key: String.t(),
          expires_at: DateTime.t(),
          quarantined_at: DateTime.t() | nil,
          last_used_at: DateTime.t() | nil,
          inserted_at: DateTime.t(),
          runtime_environment: Trigger.RuntimeEnvironment.t() | nil
        }

  schema "RevokedApiKey" do
    field(:id, :string, primary_key: true)
    field(:api_key, :string, source: :apiKey)
    field(:expires_at, Trigger.PrismaDateTime, source: :expiresAt)
    # Set when the rotated key is known to be compromised. Until `expiresAt` it can only
    # trigger tasks, instead of keeping full access for the grace period.
    field(:quarantined_at, Trigger.PrismaDateTime, source: :quarantinedAt)
    # When a quarantined key was last used, so its owner can tell whether anything still uses it.
    # Written at most once a minute, and only while the key is quarantined.
    field(:last_used_at, Trigger.PrismaDateTime, source: :lastUsedAt)
    field(:runtime_environment_id, :string, source: :runtimeEnvironmentId)
    belongs_to(:runtime_environment, Trigger.RuntimeEnvironment, foreign_key: :runtime_environment_id, define_field: false, type: :string)
    timestamps(inserted_at_source: :createdAt, updated_at: false)
  end
end