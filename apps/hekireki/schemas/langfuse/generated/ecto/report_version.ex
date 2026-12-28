defmodule Langfuse.ReportVersion do
  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          report_id: String.t(),
          version: integer(),
          author_id: String.t() | nil,
          edited_at: DateTime.t() | nil,
          layout: map() | list() | String.t() | number() | boolean(),
          report: Langfuse.Report.t() | nil
        }

  schema "report_versions" do
    field(:version, :integer, primary_key: true)
    field(:author_id, :string)
    field(:edited_at, Langfuse.PrismaDateTime)
    field(:layout, Langfuse.PrismaJson, default: %{"kind" => "default"})
    field(:report_id, :string, primary_key: true)
    belongs_to(:report, Langfuse.Report, foreign_key: :report_id, define_field: false, type: :string)
  end
end