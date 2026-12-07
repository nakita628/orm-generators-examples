defmodule Formbricks.BrandKitRetainedFile do
  @moduledoc """
  A public file a deleted workspace left in storage because a kit still showed it. The storage route
  serves it for the kit by this key, so it never scans kits per request.
  """

  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          brand_kit_id: String.t(),
          storage_key: String.t(),
          brand_kit: Formbricks.BrandKit.t() | nil
        }

  schema "BrandKitRetainedFile" do
    # The object key as the storage route reads it: `{workspace or environment id}/public/{file name}`.
    field(:storage_key, :string, primary_key: true, source: :storageKey)
    field(:brand_kit_id, :string, primary_key: true, source: :brandKitId)
    belongs_to(:brand_kit, Formbricks.BrandKit, foreign_key: :brand_kit_id, define_field: false, type: :string)
  end
end