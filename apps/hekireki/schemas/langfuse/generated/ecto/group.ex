defmodule Langfuse.Group do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Langfuse.PrismaDateTime, autogenerate: {Langfuse.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          display_name: String.t(),
          external_id: String.t() | nil,
          source: atom(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          organization: Langfuse.Organization.t() | nil,
          members: [Langfuse.GroupMembership.t()],
          role_assignments: [Langfuse.RoleAssignment.t()],
          gateway_spend_limits: [Langfuse.GatewaySpendLimit.t()],
          gateway_guardrail_assignments: [Langfuse.GatewayGuardrailAssignment.t()],
          gateway_model_access_policy_assignments: [Langfuse.GatewayModelAccessPolicyAssignment.t()]
        }

  schema "groups" do
    field(:id, :string, primary_key: true)
    field(:display_name, :string)
    field(:external_id, :string)
    field(:source, Ecto.Enum, values: [:SCIM, :MANUAL])
    belongs_to(:organization, Langfuse.Organization, foreign_key: :org_id, type: :string)
    has_many(:members, Langfuse.GroupMembership, foreign_key: :group_id, references: :id)
    has_many(:role_assignments, Langfuse.RoleAssignment, foreign_key: :group_id, references: :id)
    has_many(:gateway_spend_limits, Langfuse.GatewaySpendLimit, foreign_key: :group_id, references: :id)
    has_many(:gateway_guardrail_assignments, Langfuse.GatewayGuardrailAssignment, foreign_key: :group_id, references: :id)
    has_many(:gateway_model_access_policy_assignments, Langfuse.GatewayModelAccessPolicyAssignment, foreign_key: :group_id, references: :id)
    timestamps(inserted_at_source: :created_at)
  end
end