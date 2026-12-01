defmodule Formbricks.InstanceSetup do
  @moduledoc """
  Singleton row recording that the instance's initial setup has happened (ENG-7313).

  "Fresh instance" used to be derived from `user.count() === 0`, which re-arms the unauthenticated
  administrator sign-up whenever the last user deletes their account. Once this row exists the
  instance is never fresh again, whatever the user count. The fixed `id` is what keeps it a
  singleton: a second insert collides on the primary key.
  """

  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          id: String.t(),
          completed_at: DateTime.t()
        }

  schema "InstanceSetup" do
    field(:id, :string, primary_key: true, default: "instance")
    field(:completed_at, Formbricks.PrismaDateTime, autogenerate: true, source: :completedAt)
  end
end