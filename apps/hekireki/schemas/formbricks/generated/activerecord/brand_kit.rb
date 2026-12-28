# A brand kit (GLOSSARY "Brand kit", ADR-0067): an organization-level look that surveys use. Every
# survey stores its kit; a workspace stores its Workspace default kit; an organization may store an
# Organization default kit.
#
# styling:: [Styling] The theme, in the workspace styling shape. `allowStyleOverwrite` is the kit's
#   "Allow survey-level styling" lock: false locks the kit, which then ignores Survey-level styling.
# logo:: [Logo] The kit's logo. null = none.
# customCss:: [CustomCssStored] The kit's custom CSS, light and dark, written only by the shared save service.
# customCssPrevious:: [CustomCssStored] The one recoverable previous CSS revision, source included.
# faviconUrl:: Favicon URL for link surveys (ENG-7667). The upgrade copies the organization's whitelabel favicon.
# linkPreviewImageUrl:: Link preview (Open Graph) image URL (ENG-7667). A survey's own preview image wins over it.
# logoPlacement:: Where link surveys show the logo (ENG-7668). Upgraded kits keep today's position, top left.
# email:: The kit's email style (ADR 0099), as `ZBrandKitEmailStyle` in apps/web: only the fields an owner set
#   (logo, six colors, footer HTML). null or an absent field = follow the kit's survey style.
# availability:: All workspaces, or only the workspaces in `workspaces` (the `McpGrant` pattern).
class BrandKit < ApplicationRecord
  self.table_name = "BrandKit"
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }
  attribute :styling, default: -> { JSON.parse("{\"allowStyleOverwrite\":true}") }

  enum :logoPlacement, { top_left: "topLeft", top_center: "topCenter", top_right: "topRight", card: "card" },
       default: :top_left, validate: true
  enum :availability, { all: "all", workspaces: "workspaces" }, default: :all, prefix: true, validate: true

  validates :name, presence: true, uniqueness: { scope: :organizationId }

  belongs_to :organization, foreign_key: "organizationId", inverse_of: :brand_kits
  has_one :default_for_organization, class_name: "Organization", foreign_key: "defaultBrandKitId",
                                     inverse_of: :default_brand_kit, dependent: :restrict_with_error
  has_many :workspaces, class_name: "BrandKitWorkspace", foreign_key: "brandKitId", inverse_of: :brand_kit,
                        dependent: :destroy
  has_many :surveys, foreign_key: "brandKitId", inverse_of: :brand_kit, dependent: :restrict_with_error
  has_many :creatives, foreign_key: "brandKitId", inverse_of: :brand_kit, dependent: :restrict_with_error
  has_many :default_for_workspaces, class_name: "Workspace", foreign_key: "defaultBrandKitId",
                                    inverse_of: :default_brand_kit, dependent: :restrict_with_error
  has_many :retained_files, class_name: "BrandKitRetainedFile", foreign_key: "brandKitId", inverse_of: :brand_kit,
                            dependent: :destroy
end
