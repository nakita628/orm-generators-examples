defmodule LiteLLM.LiteLLMObjectPermissionTable do
  use Ecto.Schema

  @primary_key {:id, :string, autogenerate: {Ecto.UUID, :generate, []}, source: :object_permission_id}
  @foreign_key_type :string

  @type t :: %__MODULE__{
          id: String.t(),
          mcp_servers: [String.t()],
          mcp_access_groups: [String.t()],
          mcp_tool_permissions: map() | list() | String.t() | number() | boolean() | nil,
          vector_stores: [String.t()],
          agents: [String.t()],
          agent_access_groups: [String.t()],
          models: [String.t()],
          blocked_tools: [String.t()],
          mcp_toolsets: [String.t()],
          search_tools: [String.t()],
          mcp_tool_search_enabled: boolean() | nil,
          mcp_tool_search_ranking: String.t() | nil,
          mcp_tool_search_embedding_model: String.t() | nil,
          skills: [String.t()],
          apps: [String.t()],
          teams: [LiteLLM.LiteLLMTeamTable.t()],
          projects: [LiteLLM.LiteLLMProjectTable.t()],
          verification_tokens: [LiteLLM.LiteLLMVerificationToken.t()],
          organizations: [LiteLLM.LiteLLMOrganizationTable.t()],
          users: [LiteLLM.LiteLLMUserTable.t()],
          end_users: [LiteLLM.LiteLLMEndUserTable.t()],
          agents_table: [LiteLLM.LiteLLMAgentsTable.t()]
        }

  schema "LiteLLM_ObjectPermissionTable" do
    field(:mcp_servers, {:array, :string})
    field(:mcp_access_groups, {:array, :string})
    field(:mcp_tool_permissions, LiteLLM.PrismaJson)
    field(:vector_stores, {:array, :string})
    field(:agents, {:array, :string})
    field(:agent_access_groups, {:array, :string})
    field(:models, {:array, :string})
    field(:blocked_tools, {:array, :string})
    field(:mcp_toolsets, {:array, :string})
    field(:search_tools, {:array, :string})
    field(:mcp_tool_search_enabled, :boolean)
    field(:mcp_tool_search_ranking, :string)
    field(:mcp_tool_search_embedding_model, :string)
    field(:skills, {:array, :string})
    field(:apps, {:array, :string})
    has_many(:teams, LiteLLM.LiteLLMTeamTable, foreign_key: :object_permission_id)
    has_many(:projects, LiteLLM.LiteLLMProjectTable, foreign_key: :object_permission_id)
    has_many(:verification_tokens, LiteLLM.LiteLLMVerificationToken, foreign_key: :object_permission_id)
    has_many(:organizations, LiteLLM.LiteLLMOrganizationTable, foreign_key: :object_permission_id)
    has_many(:users, LiteLLM.LiteLLMUserTable, foreign_key: :object_permission_id)
    has_many(:end_users, LiteLLM.LiteLLMEndUserTable, foreign_key: :object_permission_id)
    has_many(:agents_table, LiteLLM.LiteLLMAgentsTable, foreign_key: :object_permission_id)
  end
end