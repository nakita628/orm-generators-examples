defmodule Formbricks.BrandKitWorkspace do
  @moduledoc """
  A workspace a brand kit with `workspaces` availability is available in.
  """

  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          brand_kit_id: String.t(),
          workspace_id: String.t(),
          brand_kit: Formbricks.BrandKit.t() | nil,
          workspace: Formbricks.Workspace.t() | nil
        }

  schema "BrandKitWorkspace" do
    field(:brand_kit_id, :string, primary_key: true, source: :brandKitId)
    field(:workspace_id, :string, primary_key: true, source: :workspaceId)
    belongs_to(:brand_kit, Formbricks.BrandKit, foreign_key: :brand_kit_id, define_field: false, type: :string)
    belongs_to(:workspace, Formbricks.Workspace, foreign_key: :workspace_id, define_field: false, type: :string)
  end
end