defmodule LangWatch.AccountSuspension do
  @moduledoc """
  One suspension of one person (account-suspension module, ADR-209): what it changed, so a rerun
  finishes it and an unsuspend gives back exactly what it took. At most one open row per person
  (a partial unique index in the migration).
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          user_id: String.t(),
          status: String.t(),
          reason: String.t(),
          actor: map() | list() | String.t() | number() | boolean(),
          failed_steps: [String.t()],
          retries: integer(),
          last_run_at: DateTime.t() | nil,
          counts: map() | list() | String.t() | number() | boolean(),
          needs_human: map() | list() | String.t() | number() | boolean(),
          was_deactivated: boolean(),
          disabled_organization_ids: [String.t()],
          stopped_project_ids: [String.t()],
          suspended_at: DateTime.t(),
          lifted_at: DateTime.t() | nil,
          lifted_by_user_id: String.t() | nil,
          lift_reason: String.t() | nil,
          lift_attempt_id: String.t() | nil,
          updated_at: DateTime.t()
        }

  schema "AccountSuspension" do
    field(:id, :string, primary_key: true)
    field(:user_id, :string, source: :userId)
    # suspending, active, failed (out of sweep retries), lifting or lifted.
    field(:status, :string)
    field(:reason, :string)
    # Who ran it: { kind: "operator" | "agent", operatorUserId, requesterId?, requestId? }.
    field(:actor, LangWatch.PrismaJson)
    # The steps the last run could not finish; empty once every step is done.
    field(:failed_steps, {:array, :string}, source: :failedSteps)
    # Sweep reruns since the last operator run; at 5 the suspension is failed.
    field(:retries, :integer, default: 0)
    # When the last run ended, or a sweep claimed a rerun.
    field(:last_run_at, LangWatch.PrismaDateTime, source: :lastRunAt)
    # What the runs changed, summed.
    field(:counts, LangWatch.PrismaJson)
    # Organizations shared with another enabled member, left for a person.
    field(:needs_human, LangWatch.PrismaJson, default: [], source: :needsHuman)
    # Whether the account was already retired before the suspension, so a lift leaves it so.
    field(:was_deactivated, :boolean, default: false, source: :wasDeactivated)
    # Memberships this suspension disabled, written before each change; a lift re-enables these.
    field(:disabled_organization_ids, {:array, :string}, source: :disabledOrganizationIds)
    # Projects whose workflow runners this suspension stopped.
    field(:stopped_project_ids, {:array, :string}, source: :stoppedProjectIds)
    field(:suspended_at, LangWatch.PrismaDateTime, autogenerate: true, source: :suspendedAt)
    field(:lifted_at, LangWatch.PrismaDateTime, source: :liftedAt)
    field(:lifted_by_user_id, :string, source: :liftedByUserId)
    field(:lift_reason, :string, source: :liftReason)
    # The lift attempt that may finish the row; a newer attempt overtakes it (ADR-209).
    field(:lift_attempt_id, :string, source: :liftAttemptId)
    timestamps(inserted_at: false, updated_at_source: :updatedAt)
  end
end