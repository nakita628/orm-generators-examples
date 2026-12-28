class FacetEvaluatorOutputConfig < ApplicationRecord
  self.primary_key = "evaluator_id"

  attribute :clustering, default: -> { JSON.parse("{}") }
  attribute :display, default: -> { JSON.parse("{}") }

  belongs_to :evaluator, inverse_of: :facet_output_config
  belongs_to :project, inverse_of: :facet_evaluator_output_configs
end
