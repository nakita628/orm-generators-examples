defmodule Langfuse.Report do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Langfuse.PrismaDateTime, autogenerate: {Langfuse.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          visibility: atom(),
          title: String.t(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          project: Langfuse.Project.t() | nil,
          owner: Langfuse.User.t() | nil,
          versions: [Langfuse.ReportVersion.t()]
        }

  schema "reports" do
    field(:id, :string, primary_key: true)
    field(:visibility, Ecto.Enum, values: [:PRIVATE, :PROJECT], default: :PRIVATE)
    field(:title, :string)
    belongs_to(:project, Langfuse.Project, foreign_key: :project_id, type: :string)
    belongs_to(:owner, Langfuse.User, foreign_key: :owner_id, type: :string)
    has_many(:versions, Langfuse.ReportVersion, foreign_key: :report_id, references: :id)
    timestamps(inserted_at_source: :created_at)
  end
end