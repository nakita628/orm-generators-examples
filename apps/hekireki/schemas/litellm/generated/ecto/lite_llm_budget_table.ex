defmodule LiteLLM.LiteLLMBudgetTable do
  use Ecto.Schema

  @primary_key {:id, :string, autogenerate: {Ecto.UUID, :generate, []}, source: :budget_id}
  @foreign_key_type :string
  @timestamps_opts [type: LiteLLM.PrismaDateTime, autogenerate: {LiteLLM.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          rollover_max_budget: float() | nil,
          name: String.t() | nil,
          max_budget: float() | nil,
          soft_budget: float() | nil,
          max_parallel_requests: integer() | nil,
          tpm_limit: integer() | nil,
          rpm_limit: integer() | nil,
          tpd_limit: integer() | nil,
          model_max_budget: map() | list() | String.t() | number() | boolean() | nil,
          model_tpm_limit: map() | list() | String.t() | number() | boolean() | nil,
          model_rpm_limit: map() | list() | String.t() | number() | boolean() | nil,
          budget_duration: String.t() | nil,
          budget_limits: map() | list() | String.t() | number() | boolean() | nil,
          cap_policy: String.t() | nil,
          budget_reset_at: DateTime.t() | nil,
          budget_reset_count: integer(),
          allowed_models: [String.t()],
          temp_budget_increase: float() | nil,
          temp_budget_expiry: DateTime.t() | nil,
          created_by: String.t(),
          updated_by: String.t(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          scopes: [LiteLLM.LiteLLMBudgetScope.t()],
          apps: [LiteLLM.LiteLLMAppTable.t()],
          app_groups: [LiteLLM.LiteLLMAppGroupTable.t()],
          app_group_org_budgets: [LiteLLM.LiteLLMAppGroupCustomerOrgTable.t()],
          app_default_tiers: [LiteLLM.LiteLLMAppTable.t()],
          app_default_members: [LiteLLM.LiteLLMAppTable.t()],
          app_org_tiers: [LiteLLM.LiteLLMAppCustomerOrgTable.t()],
          app_org_budgets: [LiteLLM.LiteLLMAppCustomerOrgTable.t()],
          app_member_budgets: [LiteLLM.LiteLLMAppCustomerMemberTable.t()],
          app_org_overrides: [LiteLLM.LiteLLMAppCustomerOrgTable.t()],
          app_org_members: [LiteLLM.LiteLLMAppCustomerOrgTable.t()],
          app_member_overrides: [LiteLLM.LiteLLMAppCustomerMemberTable.t()],
          customer_organization_defaults: [LiteLLM.LiteLLMCustomerOrganizationTable.t()],
          customer_organizations: [LiteLLM.LiteLLMCustomerOrganizationTable.t()],
          customer_teams: [LiteLLM.LiteLLMCustomerTeamTable.t()],
          customer_members: [LiteLLM.LiteLLMCustomerMemberTable.t()],
          customer_member_overrides: [LiteLLM.LiteLLMCustomerMemberTable.t()],
          customer_team_overrides: [LiteLLM.LiteLLMCustomerTeamTable.t()],
          organization: [LiteLLM.LiteLLMOrganizationTable.t()],
          projects: [LiteLLM.LiteLLMProjectTable.t()],
          keys: [LiteLLM.LiteLLMVerificationToken.t()],
          end_users: [LiteLLM.LiteLLMEndUserTable.t()],
          tags: [LiteLLM.LiteLLMTagTable.t()],
          model_access_groups: [LiteLLM.LiteLLMModelAccessGroupBudgetTable.t()],
          team_membership: [LiteLLM.LiteLLMTeamMembership.t()],
          organization_membership: [LiteLLM.LiteLLMOrganizationMembership.t()]
        }

  schema "LiteLLM_BudgetTable" do
    field(:rollover_max_budget, :float)
    field(:name, :string)
    field(:max_budget, :float)
    field(:soft_budget, :float)
    field(:max_parallel_requests, :integer)
    field(:tpm_limit, :integer)
    field(:rpm_limit, :integer)
    field(:tpd_limit, :integer)
    field(:model_max_budget, LiteLLM.PrismaJson)
    field(:model_tpm_limit, LiteLLM.PrismaJson)
    field(:model_rpm_limit, LiteLLM.PrismaJson)
    field(:budget_duration, :string)
    field(:budget_limits, LiteLLM.PrismaJson)
    field(:cap_policy, :string)
    field(:budget_reset_at, LiteLLM.PrismaDateTime)
    field(:budget_reset_count, :integer, default: 0)
    field(:allowed_models, {:array, :string})
    field(:temp_budget_increase, :float)
    field(:temp_budget_expiry, LiteLLM.PrismaDateTime)
    field(:created_by, :string)
    field(:updated_by, :string)
    has_many(:scopes, LiteLLM.LiteLLMBudgetScope, foreign_key: :budget_id)
    has_many(:apps, LiteLLM.LiteLLMAppTable, foreign_key: :budget_id)
    has_many(:app_groups, LiteLLM.LiteLLMAppGroupTable, foreign_key: :budget_id)
    has_many(:app_group_org_budgets, LiteLLM.LiteLLMAppGroupCustomerOrgTable, foreign_key: :budget_id)
    has_many(:app_default_tiers, LiteLLM.LiteLLMAppTable, foreign_key: :default_tier_budget_id)
    has_many(:app_default_members, LiteLLM.LiteLLMAppTable, foreign_key: :default_customer_member_budget_id)
    has_many(:app_org_tiers, LiteLLM.LiteLLMAppCustomerOrgTable, foreign_key: :tier_budget_id)
    has_many(:app_org_budgets, LiteLLM.LiteLLMAppCustomerOrgTable, foreign_key: :budget_id)
    has_many(:app_member_budgets, LiteLLM.LiteLLMAppCustomerMemberTable, foreign_key: :budget_id)
    has_many(:app_org_overrides, LiteLLM.LiteLLMAppCustomerOrgTable, foreign_key: :budget_override_id)
    has_many(:app_org_members, LiteLLM.LiteLLMAppCustomerOrgTable, foreign_key: :customer_member_budget_id)
    has_many(:app_member_overrides, LiteLLM.LiteLLMAppCustomerMemberTable, foreign_key: :budget_override_id)
    has_many(:customer_organization_defaults, LiteLLM.LiteLLMCustomerOrganizationTable, foreign_key: :default_budget_template_id)
    has_many(:customer_organizations, LiteLLM.LiteLLMCustomerOrganizationTable, foreign_key: :budget_id)
    has_many(:customer_teams, LiteLLM.LiteLLMCustomerTeamTable, foreign_key: :budget_id)
    has_many(:customer_members, LiteLLM.LiteLLMCustomerMemberTable, foreign_key: :budget_id)
    has_many(:customer_member_overrides, LiteLLM.LiteLLMCustomerMemberTable, foreign_key: :budget_override_id)
    has_many(:customer_team_overrides, LiteLLM.LiteLLMCustomerTeamTable, foreign_key: :budget_override_id)
    has_many(:organization, LiteLLM.LiteLLMOrganizationTable, foreign_key: :budget_id)
    has_many(:projects, LiteLLM.LiteLLMProjectTable, foreign_key: :budget_id)
    has_many(:keys, LiteLLM.LiteLLMVerificationToken, foreign_key: :budget_id)
    has_many(:end_users, LiteLLM.LiteLLMEndUserTable, foreign_key: :budget_id)
    has_many(:tags, LiteLLM.LiteLLMTagTable, foreign_key: :budget_id)
    has_many(:model_access_groups, LiteLLM.LiteLLMModelAccessGroupBudgetTable, foreign_key: :budget_id)
    has_many(:team_membership, LiteLLM.LiteLLMTeamMembership, foreign_key: :budget_id)
    has_many(:organization_membership, LiteLLM.LiteLLMOrganizationMembership, foreign_key: :budget_id)
    timestamps(inserted_at_source: :created_at)
  end
end