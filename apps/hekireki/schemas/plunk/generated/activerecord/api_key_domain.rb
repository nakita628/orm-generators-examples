class ApiKeyDomain < ApplicationRecord
  self.primary_key = %w[apiKeyId domainId]

  belongs_to :api_key, foreign_key: "apiKeyId", inverse_of: :domains
  belongs_to :domain, foreign_key: "domainId", inverse_of: :api_keys
end
