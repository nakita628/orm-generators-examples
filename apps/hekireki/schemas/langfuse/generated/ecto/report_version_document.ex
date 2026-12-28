defmodule Langfuse.ReportVersionDocument do
  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          report_id: String.t(),
          document_id: String.t(),
          version: integer(),
          title: String.t(),
          properties: map() | list() | String.t() | number() | boolean(),
          blocks: map() | list() | String.t() | number() | boolean(),
          deleted: boolean()
        }

  schema "report_version_documents" do
    field(:report_id, :string, primary_key: true)
    field(:document_id, :string, primary_key: true)
    field(:version, :integer, primary_key: true, source: :report_version)
    field(:title, :string)
    field(:properties, Langfuse.PrismaJson, default: %{})
    field(:blocks, Langfuse.PrismaJson)
    # Tombstone: if this is the latest row at or before the requested revision,
    # omit the document rather than falling back to an older row.
    field(:deleted, :boolean, default: false)
  end
end