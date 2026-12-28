# One instance-level cursor bounds repair scans; it carries no context or answer content.
class TaxonomyContextDeliveryCursor < ApplicationRecord
  self.table_name = "TaxonomyContextDeliveryCursor"

  attribute :id, default: 1
end
