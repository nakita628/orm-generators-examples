defmodule Formbricks.DashboardPageTeam do
  @moduledoc """
  One team a Dashboard page is limited to.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          page_id: String.t(),
          team_id: String.t(),
          inserted_at: DateTime.t(),
          page: Formbricks.DashboardPage.t() | nil,
          team: Formbricks.Team.t() | nil
        }

  schema "DashboardPageTeam" do
    field(:page_id, :string, primary_key: true, source: :pageId)
    field(:team_id, :string, primary_key: true, source: :teamId)
    belongs_to(:page, Formbricks.DashboardPage, foreign_key: :page_id, define_field: false, type: :string)
    belongs_to(:team, Formbricks.Team, foreign_key: :team_id, define_field: false, type: :string)
    timestamps(inserted_at_source: :created_at, updated_at: false)
  end
end