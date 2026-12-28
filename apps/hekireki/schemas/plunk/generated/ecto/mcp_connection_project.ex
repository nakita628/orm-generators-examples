defmodule Plunk.McpConnectionProject do
  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          connection_id: String.t(),
          project_id: String.t(),
          connection: Plunk.McpConnection.t() | nil,
          project: Plunk.Project.t() | nil
        }

  schema "mcp_connection_projects" do
    field(:connection_id, :string, primary_key: true, source: :connectionId)
    field(:project_id, :string, primary_key: true, source: :projectId)
    belongs_to(:connection, Plunk.McpConnection, foreign_key: :connection_id, define_field: false, type: :string)
    belongs_to(:project, Plunk.Project, foreign_key: :project_id, define_field: false, type: :string)
  end
end