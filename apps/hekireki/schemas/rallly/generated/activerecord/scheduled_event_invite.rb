# token:: Per registration link: grants access to this registration without a session. App minted at creation, CSPRNG alphanumeric ≥32 chars (nanoid customAlphabet), never a DB default so a code path that forgets to mint is caught. Rows that predate minting were backfilled with gen_random_uuid() hex
# on_guest_list:: The host chose to invite this person when booking. An event has an invite for every participant with an email, including those the host left out, so only these may be named to other guests or added to a calendar event
class ScheduledEventInvite < ApplicationRecord
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }
  attribute :on_guest_list, default: false

  enum :status, { pending: "pending", accepted: "accepted", declined: "declined", tentative: "tentative" },
       default: :pending, validate: true

  validates :uid, presence: true, uniqueness: true
  validates :token, presence: true, uniqueness: true
  validates :invitee_name, presence: true
  validates :invitee_email, presence: true, uniqueness: { scope: :scheduled_event_id }

  belongs_to :scheduled_event, inverse_of: :invites
  belongs_to :user, foreign_key: "invitee_id", optional: true, inverse_of: :scheduled_event_invites
end
