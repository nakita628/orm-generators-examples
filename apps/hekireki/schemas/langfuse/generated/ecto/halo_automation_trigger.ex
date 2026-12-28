defmodule Langfuse.HaloAutomationTrigger do
  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          id: String.t(),
          type: atom(),
          position: integer(),
          cron: String.t(),
          time_zone: String.t(),
          automation: Langfuse.HaloAutomation.t() | nil
        }

  schema "halo_automation_triggers" do
    field(:id, :string, primary_key: true)
    field(:type, Ecto.Enum, values: [:SCHEDULE])
    field(:position, :integer)
    field(:cron, :string)
    field(:time_zone, :string)
    belongs_to(:automation, Langfuse.HaloAutomation, foreign_key: :automation_id, type: :string)
  end
end