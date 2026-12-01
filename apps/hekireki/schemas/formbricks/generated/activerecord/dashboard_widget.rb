# A Widget: one block on one Dashboard page — a chart's placement, or a layout block (image, text,
# separator). Widgets are positioned on the page's 12-column grid.
#
# @property kind - What the widget shows. Only `chart` widgets reference a chart.
# @property chart - The chart a `chart` widget shows. A chart sits on a page at most once, but can sit
# on several pages of one dashboard.
# @property content - [DashboardWidgetContent] An image or text widget's own content; null otherwise
# @property layout - Grid layout configuration (x, y, width, height)
# @property order - Display order within the page
#
# content:: [DashboardWidgetContent]
# layout:: [WidgetLayout] - Grid layout: { x, y, w, h }
class DashboardWidget < ApplicationRecord
  self.table_name = "DashboardWidget"
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }
  attribute :layout, default: -> { JSON.parse("{\"x\":0,\"y\":0,\"w\":4,\"h\":12}") }
  attribute :order, default: 0

  enum :kind, { chart: "chart", image: "image", text: "text", separator: "separator" }, default: :chart, validate: true

  validates :pageId, uniqueness: { scope: :chartId, conditions: -> { where.not(chartId: nil) } }

  belongs_to :dashboard, foreign_key: "dashboardId", inverse_of: :widgets
  belongs_to :page, class_name: "DashboardPage", foreign_key: "pageId", inverse_of: :widgets
  belongs_to :chart, foreign_key: "chartId", optional: true, inverse_of: :widgets
end
