class GatewayGuardrail < ApplicationRecord
  self.inheritance_column = nil
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }
  attribute :config, default: -> { JSON.parse("{}") }

  enum :type, { regex: "REGEX", bedrock: "BEDROCK", openai_moderation: "OPENAI_MODERATION", lakera: "LAKERA", decision_model: "DECISION_MODEL" },
       default: :regex, validate: true
  enum :action, { block: "BLOCK", log: "LOG", redact: "REDACT", enforce: "ENFORCE" }, validate: true
  enum :scope, { last_turn: "LAST_TURN", entire_input: "ENTIRE_INPUT", output: "OUTPUT", last_turn_and_output: "LAST_TURN_AND_OUTPUT", entire_input_and_output: "ENTIRE_INPUT_AND_OUTPUT" },
       default: :last_turn, validate: true

  validates :name, presence: true, uniqueness: { scope: :organization_id }

  belongs_to :organization, inverse_of: :gateway_guardrails
  belongs_to :created_by_user, class_name: "User", foreign_key: "created_by", optional: true,
                               inverse_of: :gateway_guardrails_created
  has_many :assignments, class_name: "GatewayGuardrailAssignment", foreign_key: "guardrail_id", inverse_of: :guardrail,
                         dependent: :destroy
end
