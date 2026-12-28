defmodule Formbricks.BrandKit do
  @moduledoc """
  A brand kit (GLOSSARY "Brand kit", ADR-0067): an organization-level look that surveys use. Every
  survey stores its kit; a workspace stores its Workspace default kit; an organization may store an
  Organization default kit.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          name: String.t(),
          styling: map() | list() | String.t() | number() | boolean(),
          logo: map() | list() | String.t() | number() | boolean() | nil,
          custom_css: map() | list() | String.t() | number() | boolean() | nil,
          custom_css_previous: map() | list() | String.t() | number() | boolean() | nil,
          favicon_url: String.t() | nil,
          link_preview_image_url: String.t() | nil,
          logo_placement: atom(),
          email: map() | list() | String.t() | number() | boolean() | nil,
          availability: atom(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          organization: Formbricks.Organization.t() | nil,
          default_for_organization: Formbricks.Organization.t() | nil,
          workspaces: [Formbricks.BrandKitWorkspace.t()],
          surveys: [Formbricks.Survey.t()],
          creatives: [Formbricks.Creative.t()],
          default_for_workspaces: [Formbricks.Workspace.t()],
          retained_files: [Formbricks.BrandKitRetainedFile.t()]
        }

  schema "BrandKit" do
    field(:id, :string, primary_key: true)
    field(:name, :string)
    # [Styling] The theme, in the workspace styling shape. `allowStyleOverwrite` is the kit's
    # "Allow survey-level styling" lock: false locks the kit, which then ignores Survey-level styling.
    field(:styling, Formbricks.PrismaJson, default: %{"allowStyleOverwrite" => true})
    # [Logo] The kit's logo. null = none.
    field(:logo, Formbricks.PrismaJson)
    # [CustomCssStored] The kit's custom CSS, light and dark, written only by the shared save service.
    field(:custom_css, Formbricks.PrismaJson, source: :customCss)
    # [CustomCssStored] The one recoverable previous CSS revision, source included.
    field(:custom_css_previous, Formbricks.PrismaJson, source: :customCssPrevious)
    # Favicon URL for link surveys (ENG-7667). The upgrade copies the organization's whitelabel favicon.
    field(:favicon_url, :string, source: :faviconUrl)
    # Link preview (Open Graph) image URL (ENG-7667). A survey's own preview image wins over it.
    field(:link_preview_image_url, :string, source: :linkPreviewImageUrl)
    # Where link surveys show the logo (ENG-7668). Upgraded kits keep today's position, top left.
    field(:logo_placement, Ecto.Enum, values: [:topLeft, :topCenter, :topRight, :card], default: :topLeft, source: :logoPlacement)
    # The kit's email style (ADR 0099), as `ZBrandKitEmailStyle` in apps/web: only the fields an owner set
    # (logo, six colors, footer HTML). null or an absent field = follow the kit's survey style.
    field(:email, Formbricks.PrismaJson)
    # All workspaces, or only the workspaces in `workspaces` (the `McpGrant` pattern).
    field(:availability, Ecto.Enum, values: [:all, :workspaces], default: :all)
    field(:organization_id, :string, source: :organizationId)
    belongs_to(:organization, Formbricks.Organization, foreign_key: :organization_id, define_field: false, type: :string)
    has_one(:default_for_organization, Formbricks.Organization, foreign_key: :default_brand_kit_id, references: :id)
    has_many(:workspaces, Formbricks.BrandKitWorkspace, foreign_key: :brand_kit_id, references: :id)
    has_many(:surveys, Formbricks.Survey, foreign_key: :brand_kit_id, references: :id)
    has_many(:creatives, Formbricks.Creative, foreign_key: :brand_kit_id, references: :id)
    has_many(:default_for_workspaces, Formbricks.Workspace, foreign_key: :default_brand_kit_id, references: :id)
    has_many(:retained_files, Formbricks.BrandKitRetainedFile, foreign_key: :brand_kit_id, references: :id)
    timestamps(inserted_at_source: :created_at)
  end
end