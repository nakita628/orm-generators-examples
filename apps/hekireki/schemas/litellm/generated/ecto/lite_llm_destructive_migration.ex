defmodule LiteLLM.LiteLLMDestructiveMigration do
  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          migration_name: String.t(),
          applied_at: DateTime.t()
        }

  schema "LiteLLM_DestructiveMigration" do
    field(:migration_name, :string, primary_key: true)
    field(:applied_at, LiteLLM.PrismaDateTime, autogenerate: true)
  end
end