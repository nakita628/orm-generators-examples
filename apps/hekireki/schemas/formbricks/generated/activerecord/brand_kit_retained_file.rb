# A public file a deleted workspace left in storage because a kit still showed it. The storage route
# serves it for the kit by this key, so it never scans kits per request.
#
# storageKey:: The object key as the storage route reads it: `{workspace or environment id}/public/{file name}`.
class BrandKitRetainedFile < ApplicationRecord
  self.table_name = "BrandKitRetainedFile"
  self.primary_key = %w[storageKey brandKitId]

  belongs_to :brand_kit, foreign_key: "brandKitId", inverse_of: :retained_files
end
