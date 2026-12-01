defmodule Postiz.AutomationRun do
  use Ecto.Schema

  @primary_key {:id, :string, autogenerate: {Ecto.UUID, :generate, []}}
  @foreign_key_type :string
  @timestamps_opts [type: Postiz.PrismaDateTime, autogenerate: {Postiz.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          integration_id: String.t(),
          platform: String.t(),
          account_id: String.t(),
          post_id: String.t() | nil,
          release_id: String.t(),
          event_id: String.t(),
          sender_id: String.t(),
          sender_name: String.t() | nil,
          text: String.t(),
          status: atom(),
          reason: String.t() | nil,
          reply_id: String.t() | nil,
          message_id: String.t() | nil,
          recipient_id: String.t() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          automation: Postiz.Automation.t() | nil,
          organization: Postiz.Organization.t() | nil
        }

  schema "AutomationRun" do
    field(:integration_id, :string, source: :integrationId)
    field(:platform, :string)
    field(:account_id, :string, source: :accountId)
    field(:post_id, :string, source: :postId)
    field(:release_id, :string, source: :releaseId)
    field(:event_id, :string, source: :eventId)
    field(:sender_id, :string, source: :senderId)
    field(:sender_name, :string, source: :senderName)
    field(:text, :string)
    field(:status, Ecto.Enum, values: [:QUEUED, :SENT, :SKIPPED, :FAILED], default: :QUEUED)
    field(:reason, :string)
    field(:reply_id, :string, source: :replyId)
    field(:message_id, :string, source: :messageId)
    field(:recipient_id, :string, source: :recipientId)
    field(:automation_id, :string, source: :automationId)
    field(:organization_id, :string, source: :organizationId)
    belongs_to(:automation, Postiz.Automation, foreign_key: :automation_id, define_field: false)
    belongs_to(:organization, Postiz.Organization, foreign_key: :organization_id, define_field: false)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end