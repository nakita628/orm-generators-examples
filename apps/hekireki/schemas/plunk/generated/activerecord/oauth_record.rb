# What the OAuth server behind the hosted MCP endpoint stores: clients, grants, codes and tokens.
# `id` is "<model>:<sha256 of the token or id>", so a copy of this table contains no usable token.
class OauthRecord < ApplicationRecord
  alias_attribute :created_at, :createdAt

  validates :model, presence: true
  validates :payload, exclusion: { in: [ nil ] }
end
