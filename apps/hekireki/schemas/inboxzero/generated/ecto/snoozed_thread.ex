defmodule InboxZero.SnoozedThread do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: InboxZero.PrismaDateTime, autogenerate: {InboxZero.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          thread_id: String.t(),
          scheduled_for: DateTime.t(),
          status: atom(),
          client_mutation_id: String.t() | nil,
          client_mutation_payload_hash: String.t() | nil,
          archive_started: boolean(),
          archive_claimed_at: DateTime.t() | nil,
          pending_archive_message_id: String.t() | nil,
          pending_archive_dispatched_at: DateTime.t() | nil,
          archive_folder_id: String.t() | nil,
          inbox_folder_id: String.t() | nil,
          restore_message_ids: [String.t()],
          target_outcomes: map() | list() | String.t() | number() | boolean() | nil,
          pending_rollback_message_ids: [String.t()],
          rollback_dispatched_at: DateTime.t() | nil,
          rollback_archive_observed_ids: [String.t()],
          updated_at: DateTime.t(),
          email_account: InboxZero.EmailAccount.t() | nil
        }

  schema "SnoozedThread" do
    field(:id, :string, primary_key: true)
    field(:thread_id, :string, source: :threadId)
    field(:scheduled_for, InboxZero.PrismaDateTime, source: :scheduledFor)
    field(:status, Ecto.Enum, values: [:PREPARING, :PENDING, :EXECUTING, :COMPLETED, :CANCELLED], default: :PENDING)
    field(:client_mutation_id, :string, source: :clientMutationId)
    field(:client_mutation_payload_hash, :string, source: :clientMutationPayloadHash)
    field(:archive_started, :boolean, default: false, source: :archiveStarted)
    field(:archive_claimed_at, InboxZero.PrismaDateTime, source: :archiveClaimedAt)
    field(:pending_archive_message_id, :string, source: :pendingArchiveMessageId)
    field(:pending_archive_dispatched_at, InboxZero.PrismaDateTime, source: :pendingArchiveDispatchedAt)
    field(:archive_folder_id, :string, source: :archiveFolderId)
    field(:inbox_folder_id, :string, source: :inboxFolderId)
    field(:restore_message_ids, {:array, :string}, source: :restoreMessageIds)
    field(:target_outcomes, InboxZero.PrismaJson, source: :targetOutcomes)
    field(:pending_rollback_message_ids, {:array, :string}, source: :pendingRollbackMessageIds)
    field(:rollback_dispatched_at, InboxZero.PrismaDateTime, source: :rollbackDispatchedAt)
    field(:rollback_archive_observed_ids, {:array, :string}, source: :rollbackArchiveObservedIds)
    field(:email_account_id, :string, source: :emailAccountId)
    belongs_to(:email_account, InboxZero.EmailAccount, foreign_key: :email_account_id, define_field: false, type: :string)
    timestamps(inserted_at: false, updated_at_source: :updatedAt)
  end
end