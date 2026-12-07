defmodule LangWatch.BugReport do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          source: String.t(),
          kind: String.t(),
          title: String.t(),
          summary: String.t() | nil,
          session_data: String.t() | nil,
          session_truncated: boolean(),
          agent: String.t() | nil,
          contact_email: String.t() | nil,
          cli_version: String.t() | nil,
          linked_project_id: String.t() | nil,
          metadata: map() | list() | String.t() | number() | boolean() | nil,
          screening_verdict: String.t() | nil,
          screening_reasons: [String.t()],
          caller_bucket: String.t() | nil,
          title_fingerprint: String.t() | nil,
          inserted_at: DateTime.t()
        }

  schema "BugReport" do
    field(:id, :string, primary_key: true)
    field(:source, :string)
    field(:kind, :string)
    field(:title, :string)
    field(:summary, :string)
    field(:session_data, :string, source: :sessionData)
    field(:session_truncated, :boolean, default: false, source: :sessionTruncated)
    field(:agent, :string)
    field(:contact_email, :string, source: :contactEmail)
    field(:cli_version, :string, source: :cliVersion)
    field(:linked_project_id, :string, source: :linkedProjectId)
    field(:metadata, LangWatch.PrismaJson)
    # Intake screening: "ok" or "suspicious"; null on reports filed before screening.
    field(:screening_verdict, :string, source: :screeningVerdict)
    field(:screening_reasons, {:array, :string}, source: :screeningReasons)
    # A hash of the caller's rate-limit bucket, never the address.
    field(:caller_bucket, :string, source: :callerBucket)
    # A hash of the title's shape (case, digits, punctuation and spacing collapsed).
    field(:title_fingerprint, :string, source: :titleFingerprint)
    timestamps(inserted_at_source: :createdAt, updated_at: false)
  end
end