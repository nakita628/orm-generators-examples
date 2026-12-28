defmodule Plunk.ApiKeyDomain do
  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          api_key_id: String.t(),
          domain_id: String.t(),
          api_key: Plunk.ApiKey.t() | nil,
          domain: Plunk.Domain.t() | nil
        }

  schema "api_key_domains" do
    field(:api_key_id, :string, primary_key: true, source: :apiKeyId)
    field(:domain_id, :string, primary_key: true, source: :domainId)
    belongs_to(:api_key, Plunk.ApiKey, foreign_key: :api_key_id, define_field: false, type: :string)
    belongs_to(:domain, Plunk.Domain, foreign_key: :domain_id, define_field: false, type: :string)
  end
end