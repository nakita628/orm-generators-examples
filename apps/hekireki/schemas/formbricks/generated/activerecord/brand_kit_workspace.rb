# A workspace a brand kit with `workspaces` availability is available in.
class BrandKitWorkspace < ApplicationRecord
  self.table_name = "BrandKitWorkspace"
  self.primary_key = %w[brandKitId workspaceId]

  belongs_to :brand_kit, foreign_key: "brandKitId", inverse_of: :workspaces
  belongs_to :workspace, foreign_key: "workspaceId", inverse_of: :brand_kits
end
