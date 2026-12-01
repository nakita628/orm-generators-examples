defmodule Formbricks.DashboardWidget do
  @moduledoc """
  A Widget: one block on one Dashboard page — a chart's placement, or a layout block (image, text,
  separator). Widgets are positioned on the page's 12-column grid.

  @property kind - What the widget shows. Only `chart` widgets reference a chart.
  @property chart - The chart a `chart` widget shows. A chart sits on a page at most once, but can sit
  on several pages of one dashboard.
  @property content - [DashboardWidgetContent] An image or text widget's own content; null otherwise
  @property layout - Grid layout configuration (x, y, width, height)
  @property order - Display order within the page
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          kind: atom(),
          content: map() | list() | String.t() | number() | boolean() | nil,
          layout: map() | list() | String.t() | number() | boolean(),
          order: integer(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          dashboard: Formbricks.Dashboard.t() | nil,
          page: Formbricks.DashboardPage.t() | nil,
          chart: Formbricks.Chart.t() | nil
        }

  schema "DashboardWidget" do
    field(:id, :string, primary_key: true)
    field(:kind, Ecto.Enum, values: [:chart, :image, :text, :separator], default: :chart)
    # [DashboardWidgetContent]
    field(:content, Formbricks.PrismaJson)
    # [WidgetLayout] - Grid layout: { x, y, w, h }
    field(:layout, Formbricks.PrismaJson, default: %{"x" => 0, "y" => 0, "w" => 4, "h" => 12})
    field(:order, :integer, default: 0)
    field(:dashboard_id, :string, source: :dashboardId)
    field(:page_id, :string, source: :pageId)
    field(:chart_id, :string, source: :chartId)
    belongs_to(:dashboard, Formbricks.Dashboard, foreign_key: :dashboard_id, define_field: false, type: :string)
    belongs_to(:page, Formbricks.DashboardPage, foreign_key: :page_id, define_field: false, type: :string)
    belongs_to(:chart, Formbricks.Chart, foreign_key: :chart_id, define_field: false, type: :string)
    timestamps(inserted_at_source: :created_at)
  end
end