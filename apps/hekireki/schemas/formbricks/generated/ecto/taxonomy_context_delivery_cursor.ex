defmodule Formbricks.TaxonomyContextDeliveryCursor do
  @moduledoc """
  One instance-level cursor bounds repair scans; it carries no context or answer content.
  """

  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          id: integer(),
          last_dataset_id: String.t() | nil
        }

  schema "TaxonomyContextDeliveryCursor" do
    field(:id, :integer, primary_key: true, default: 1)
    field(:last_dataset_id, :string, source: :lastDatasetId)
  end
end