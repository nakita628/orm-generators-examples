# One person's card in #new-signups (ADR-228): the state it is drawn from, each event's personal
# details, and its Slack message. Found by its inbox; swept at 90 days. Erasure tombstones the
# row (no address, details or state left); what stays in Slack follows ADR-228's own cleanup
# rules, not this row's. Platform-wide. Owned by the organization module.
#
# cardKey:: A random id, the card's aggregate id in the event log: nothing links it to a person once
#   this row is erased.
# inbox:: The inbox the card is found by (`cardInboxOf`): every alias of one inbox shares it.
# email:: The first address seen for this inbox.
# details:: Each event's personal details (address, company and organisation names), by event key.
# state:: The card lane's fold: verdict, chips, thread lines, applied keys, announcement. Null until then.
# verdict:: The verdict word, beside the state, for the flood count and the digest.
# announcement:: null not shown yet, `held` for the flood digest, `digest`, or `card` shown.
# userIds:: Live card: every account linked to its inbox. Tombstone or account marker: the accounts it
#   refuses (ADR-228 v4 bot review).
# postedLineKeys:: Event keys whose thread line Slack has.
# scrubbedLineKeys:: Line keys of an erased account scrubbed from a live card, for its lane to delete in Slack.
# scrubs:: Counts scrubs of an erased account: a lane's save from before one fails and is retried.
# pendingLineKey:: The line being posted when a run stopped; looked up in the thread before it is posted again.
# erasedAt:: Set when the person was erased: the row is a tombstone (no address, no details) that stops a
#   late event recreating the card, until the 90-day sweep.
# announcedAt:: When the card last turned shown or held; the flood counts refusals by it.
# unsent:: Events whose send failed in their request, by event key: the digest run sends them again.
# erasedPost:: On a tombstone: the message key and attempt time of a post whose id was never saved, so a
#   retried lane can find that message and delete it.
class SignUpCard < ApplicationRecord
  self.table_name = "SignUpCard"
  self.primary_key = "cardKey"

  attribute :details, default: -> { JSON.parse("{}") }
  attribute :userIds, default: -> { [] }
  attribute :postedLineKeys, default: -> { [] }
  attribute :scrubbedLineKeys, default: -> { [] }
  attribute :scrubs, default: 0
  alias_attribute :created_at, :createdAt
  alias_attribute :updated_at, :updatedAt

  validates :inbox, presence: true, uniqueness: true
  validates :email, presence: true
end
