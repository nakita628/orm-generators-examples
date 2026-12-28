class McpConnectionProject < ApplicationRecord
  self.primary_key = %w[connectionId projectId]

  belongs_to :connection, class_name: "McpConnection", foreign_key: "connectionId", inverse_of: :projects
  belongs_to :project, foreign_key: "projectId", inverse_of: :mcp_connections
end
