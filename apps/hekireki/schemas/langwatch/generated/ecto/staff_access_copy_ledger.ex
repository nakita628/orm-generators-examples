defmodule LangWatch.StaffAccessCopyLedger do
  @moduledoc """
  The organization copy ledger (staff-access module ADR-002): which source object a copy made
  which target object from, so a rerun into the same organization adds only what is new.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          request_id: String.t(),
          source_organization_id: String.t(),
          target_organization_id: String.t(),
          kind: String.t(),
          source_id: String.t(),
          target_id: String.t() | nil,
          source_project_id: String.t(),
          target_project_id: String.t() | nil,
          incomplete: String.t() | nil,
          inserted_at: DateTime.t()
        }

  schema "StaffAccessCopyLedger" do
    field(:id, :string, primary_key: true)
    field(:request_id, :string, source: :requestId)
    field(:source_organization_id, :string, source: :sourceOrganizationId)
    field(:target_organization_id, :string, source: :targetOrganizationId)
    field(:kind, :string)
    field(:source_id, :string, source: :sourceId)
    # Null while the source is reserved and its target is not made yet.
    field(:target_id, :string, source: :targetId)
    field(:source_project_id, :string, source: :sourceProjectId)
    field(:target_project_id, :string, source: :targetProjectId)
    # Why the made target is short of its source, e.g. a prompt missing later versions.
    field(:incomplete, :string)
    timestamps(inserted_at_source: :createdAt, updated_at: false)
  end
end