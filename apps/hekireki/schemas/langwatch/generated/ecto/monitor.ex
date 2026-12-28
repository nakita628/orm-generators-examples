defmodule LangWatch.Monitor do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          check_type: String.t(),
          name: String.t(),
          slug: String.t(),
          execution_mode: atom(),
          enabled: boolean(),
          preconditions: map() | list() | String.t() | number() | boolean(),
          parameters: map() | list() | String.t() | number() | boolean(),
          mappings: map() | list() | String.t() | number() | boolean() | nil,
          sample: float(),
          level: String.t(),
          thread_idle_timeout: integer() | nil,
          auto_paused_at: DateTime.t() | nil,
          auto_paused_reason: String.t() | nil,
          auto_paused_cause: String.t() | nil,
          evaluator_label: String.t() | nil,
          created_by_id: String.t() | nil,
          updated_by_id: String.t() | nil,
          query: String.t() | nil,
          end_rule: map() | list() | String.t() | number() | boolean() | nil,
          schedule: map() | list() | String.t() | number() | boolean() | nil,
          daily_cap_usd: float() | nil,
          capped_until: DateTime.t() | nil,
          match_plan: map() | list() | String.t() | number() | boolean() | nil,
          system_created: boolean(),
          batch_starts_at: DateTime.t() | nil,
          evaluator_since: DateTime.t() | nil,
          pii_enabled_at: DateTime.t() | nil,
          pii_price_confirmed_at: DateTime.t() | nil,
          preconditions_after_query: boolean(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          project: LangWatch.Project.t() | nil,
          experiment: LangWatch.Experiment.t() | nil,
          evaluator: LangWatch.Evaluator.t() | nil
        }

  schema "Monitor" do
    field(:id, :string, primary_key: true)
    field(:check_type, :string, source: :checkType)
    field(:name, :string)
    field(:slug, :string)
    field(:execution_mode, Ecto.Enum, values: [:ON_MESSAGE, :AS_GUARDRAIL, :MANUALLY], default: :ON_MESSAGE, source: :executionMode)
    field(:enabled, :boolean, default: true)
    field(:preconditions, LangWatch.PrismaJson)
    field(:parameters, LangWatch.PrismaJson)
    field(:mappings, LangWatch.PrismaJson)
    field(:sample, :float, default: 1.0)
    field(:level, :string, default: "trace")
    field(:thread_idle_timeout, :integer, source: :threadIdleTimeout)
    field(:auto_paused_at, LangWatch.PrismaDateTime, source: :autoPausedAt)
    field(:auto_paused_reason, :string, source: :autoPausedReason)
    field(:auto_paused_cause, :string, source: :autoPausedCause)
    field(:evaluator_label, :string, source: :evaluatorLabel)
    field(:created_by_id, :string, source: :createdById)
    field(:updated_by_id, :string, source: :updatedById)
    field(:query, :string)
    field(:end_rule, LangWatch.PrismaJson, source: :endRule)
    field(:schedule, LangWatch.PrismaJson)
    field(:daily_cap_usd, :float, source: :dailyCapUsd)
    field(:capped_until, LangWatch.PrismaDateTime, source: :cappedUntil)
    field(:match_plan, LangWatch.PrismaJson, source: :matchPlan)
    field(:system_created, :boolean, default: false, source: :systemCreated)
    field(:batch_starts_at, LangWatch.PrismaDateTime, source: :batchStartsAt)
    field(:evaluator_since, LangWatch.PrismaDateTime, source: :evaluatorSince)
    field(:pii_enabled_at, LangWatch.PrismaDateTime, source: :piiEnabledAt)
    field(:pii_price_confirmed_at, LangWatch.PrismaDateTime, source: :piiPriceConfirmedAt)
    field(:preconditions_after_query, :boolean, default: false, source: :preconditionsAfterQuery)
    field(:project_id, :string, source: :projectId)
    field(:experiment_id, :string, source: :experimentId)
    field(:evaluator_id, :string, source: :evaluatorId)
    belongs_to(:project, LangWatch.Project, foreign_key: :project_id, define_field: false, type: :string)
    belongs_to(:experiment, LangWatch.Experiment, foreign_key: :experiment_id, define_field: false, type: :string)
    belongs_to(:evaluator, LangWatch.Evaluator, foreign_key: :evaluator_id, define_field: false, type: :string)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end