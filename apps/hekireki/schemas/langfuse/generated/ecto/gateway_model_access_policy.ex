defmodule Langfuse.GatewayModelAccessPolicy do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Langfuse.PrismaDateTime, autogenerate: {Langfuse.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          name: String.t(),
          allowed_models: map() | list() | String.t() | number() | boolean(),
          only_priced_models: boolean(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          organization: Langfuse.Organization.t() | nil,
          created_by_user: Langfuse.User.t() | nil,
          assignments: [Langfuse.GatewayModelAccessPolicyAssignment.t()]
        }

  schema "gateway_model_access_policies" do
    field(:id, :string, primary_key: true)
    field(:name, :string)
    field(:allowed_models, Langfuse.PrismaJson, default: [])
    field(:only_priced_models, :boolean, default: false)
    belongs_to(:organization, Langfuse.Organization, foreign_key: :organization_id, type: :string)
    belongs_to(:created_by_user, Langfuse.User, foreign_key: :created_by, type: :string)
    has_many(:assignments, Langfuse.GatewayModelAccessPolicyAssignment, foreign_key: :policy_id, references: :id)
    timestamps(inserted_at_source: :created_at)
  end
end