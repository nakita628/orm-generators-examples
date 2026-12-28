# The copy of an event in its host's own calendar. The calendar provider
# invites the guests from it.
#
# user_id:: Whose calendar it is in: the poll owner at booking, not whoever booked
# provider_account_id:: The account rather than the connection, so an account that is disconnected and connected again can still remove the event
# provider_event_id:: Chosen by Rallly before the request, so a repeated create cannot make a second event
# time_zone:: Anchors a floating time, fixed at booking so the event matches the meeting
# url:: Where the host opens it. Set once the provider confirmed the event
# failure_reason:: Why it could not be created. Set means the guests got Rallly's invites
# notify_guests:: Whether the provider tells the guests when the event is removed
# attempts:: Tries at removing it
class CalendarEntry < ApplicationRecord
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }
  attribute :notify_guests, default: true
  attribute :attempts, default: 0

  enum :status, { pending: "pending", created: "created", failed: "failed", removing: "removing", removed: "removed", remove_failed: "remove_failed" },
       default: :pending, validate: true

  validates :scheduled_event_id, uniqueness: true
  validates :provider, presence: true
  validates :provider_account_id, presence: true
  validates :provider_calendar_id, presence: true
  validates :provider_event_id, presence: true

  belongs_to :scheduled_event
  belongs_to :user, inverse_of: :calendar_entries
end
