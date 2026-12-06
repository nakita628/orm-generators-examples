# A sign-up email domain a platform operator banned (ADR-218): it and every subdomain are refused
# at sign-up as a throwaway address. Platform-wide; owned by the organization module.
#
# domain:: Lowercase, no leading `@` or dot, at least two labels.
# bannedById:: The operator who banned it, or who approved the agent that did.
# via:: `ops` (the Ops screen) or `agent` (an approved staff access session).
# staffAccessRequestId:: The staff access request an agent's ban ran under.
class BannedEmailDomain < ApplicationRecord
  self.table_name = "BannedEmailDomain"

  attribute :via, default: "ops"
  alias_attribute :created_at, :createdAt

  validates :domain, presence: true, uniqueness: true
  validates :bannedById, presence: true
end
