defmodule Typebot.PendingFileDeletion do
  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          id: String.t(),
          workspace_id: String.t(),
          typebot_id: String.t(),
          result_ids: map() | list() | String.t() | number() | boolean(),
          delete_bot: boolean(),
          export_version: String.t() | nil,
          stores: map() | list() | String.t() | number() | boolean(),
          recheck: boolean(),
          next_attempt_at: DateTime.t()
        }

  schema "PendingFileDeletion" do
    field(:id, :string, primary_key: true)
    field(:workspace_id, :string, source: :workspaceId)
    field(:typebot_id, :string, source: :typebotId)
    field(:result_ids, Typebot.PrismaJson, source: :resultIds)
    field(:delete_bot, :boolean, source: :deleteBot)
    field(:export_version, :string, source: :exportVersion)
    field(:stores, Typebot.PrismaJson)
    field(:recheck, :boolean, default: false)
    field(:next_attempt_at, Typebot.PrismaDateTime, autogenerate: true, source: :nextAttemptAt)
  end
end