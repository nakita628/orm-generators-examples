defmodule Typebot.PendingWorkspaceCleanup do
  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          workspace_id: String.t(),
          requested_by_id: String.t() | nil,
          claimable_custom_plan_id: String.t() | nil,
          checkout_expires_at: DateTime.t(),
          stripe_ids: map() | list() | String.t() | number() | boolean(),
          stripe_id_to_recheck: String.t() | nil,
          stripe_recheck_at: DateTime.t() | nil,
          has_files_to_delete: boolean(),
          workflow_id: String.t() | nil,
          claimed_until: DateTime.t() | nil
        }

  schema "PendingWorkspaceCleanup" do
    field(:workspace_id, :string, primary_key: true, source: :workspaceId)
    field(:requested_by_id, :string, source: :requestedById)
    field(:claimable_custom_plan_id, :string, source: :claimableCustomPlanId)
    field(:checkout_expires_at, Typebot.PrismaDateTime, source: :checkoutExpiresAt)
    field(:stripe_ids, Typebot.PrismaJson, source: :stripeIds)
    field(:stripe_id_to_recheck, :string, source: :stripeIdToRecheck)
    field(:stripe_recheck_at, Typebot.PrismaDateTime, source: :stripeRecheckAt)
    field(:has_files_to_delete, :boolean, source: :hasFilesToDelete)
    field(:workflow_id, :string, source: :workflowId)
    field(:claimed_until, Typebot.PrismaDateTime, source: :claimedUntil)
  end
end