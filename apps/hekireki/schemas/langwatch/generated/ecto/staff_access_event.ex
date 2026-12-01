defmodule LangWatch.StaffAccessEvent do
  @moduledoc """
  The trail: one row per call a staff session made, written before its handler ran.
  """

  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          id: String.t(),
          request_id: String.t(),
          at: DateTime.t(),
          method: String.t(),
          path: String.t(),
          operation: String.t(),
          function_name: String.t() | nil,
          function_input: String.t() | nil,
          row_count: integer() | nil,
          permissions: [String.t()],
          organization_id: String.t() | nil,
          project_id: String.t() | nil,
          status: integer() | nil,
          error_code: String.t() | nil,
          duration_ms: integer() | nil,
          ip_address: String.t() | nil,
          user_agent: String.t() | nil
        }

  schema "StaffAccessEvent" do
    field(:id, :string, primary_key: true)
    field(:request_id, :string, source: :requestId)
    field(:at, LangWatch.PrismaDateTime, autogenerate: true)
    field(:method, :string)
    field(:path, :string)
    field(:operation, :string)
    # The ops function called, its input as JSON, and how many rows it answered.
    field(:function_name, :string, source: :functionName)
    field(:function_input, :string, source: :functionInput)
    field(:row_count, :integer, source: :rowCount)
    field(:permissions, {:array, :string})
    field(:organization_id, :string, source: :organizationId)
    field(:project_id, :string, source: :projectId)
    field(:status, :integer)
    field(:error_code, :string, source: :errorCode)
    field(:duration_ms, :integer, source: :durationMs)
    field(:ip_address, :string, source: :ipAddress)
    field(:user_agent, :string, source: :userAgent)
  end
end