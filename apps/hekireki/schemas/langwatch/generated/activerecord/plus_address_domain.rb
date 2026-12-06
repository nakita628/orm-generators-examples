# The email domains that allow plus-addressed sign-ups (ADR-221); organization owns it.
#
# domain:: Lowercase ASCII, no leading `@` or dot, at least two labels.
# allowedById:: The operator who allowed it, or who approved the agent that did; null for the seed.
# via:: `ops` (the Ops screen), `agent` (an approved staff access session) or `seed` (migration).
# staffAccessRequestId:: The staff access request an agent's change ran under.
class PlusAddressDomain < ApplicationRecord
  self.table_name = "PlusAddressDomain"

  attribute :via, default: "ops"
  alias_attribute :created_at, :createdAt

  validates :domain, presence: true, uniqueness: true
end
