# An organization whose PII redaction model LangWatch pays for, owned by data-privacy: when one
# of its admins accepted paying instead, whether staff keep it free whatever its admins change,
# and the last month operators heard its cap was reached.
#
# checksFreeMonthlyNanoUsd:: Staff keep PII checks free up to this much a month at list price; null when not.
# checksMaximumNanoUsd:: The monthly maximum staff set on PII checks; null for the default.
# checksNoticedMonth:: The last maximum notice sent for checks, kept as capNoticedMonth is.
# checksNoticedMaximumNanoUsd:: The maximum that notice named, and whether the checks were paid for; another has its own.
class PiiModelFinancing < ApplicationRecord
  self.table_name = "PiiModelFinancing"
  self.primary_key = "organizationId"

  attribute :keptFree, default: false
  alias_attribute :updated_at, :updatedAt
end
