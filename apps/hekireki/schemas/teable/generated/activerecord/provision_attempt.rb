# Durable ownership evidence for one in-flight v1 provisioning attempt.
# A stale row is the only proof the reconciler accepts that the writer which
# left a resource `pending` is gone; a `pending` resource without one has an
# unknown owner and is never converged automatically.
class ProvisionAttempt < ApplicationRecord
  self.table_name = "provision_attempt"
  self.primary_key = %w[resource_type resource_id]

  validates :attempt_id, presence: true
  validates :owner, presence: true
end
