# A feedback button, a banner or a Pop-up. Opens at most one Destination: a survey (`surveyId`), a link
# (`linkUrl`) or, for a feedback button or a banner, a Pop-up (`popupId`), never more than one.
#
# @property type - Fixed at creation.
# @property content - Per-type JSON (`FeedbackButtonContent` / `BannerContent` / `PopupContent` in the v3 spec), texts keyed by locale code.
# @property styling - Per-type JSON (`FeedbackButtonStyling` / `BannerStyling` / `PopupStyling` in the v3 spec). A Pop-up's kit is `brandKitId`, not part of the JSON.
# @property survey - The Destination survey, in the same workspace by construction of the composite key. For a Pop-up: the survey its Survey item holds, or the one its Button opens.
# @property brandKit - The brand kit a Pop-up wears (ADR 0109); `null` for the other types.
# @property popup - The Pop-up a feedback button or a banner opens, in the same workspace by construction of the composite key.
# @property delaySeconds - A Pop-up's delay before it shows; `null` or 0 is none. Pop-ups only.
# @property showConditions - Show when (`ZShowConditions`, shared with surveys); null always shows.
# @property autoSelectLanguage - The browser's language picks the texts' language when the site sets none; null (never chosen, as on Survey) is off.
class Creative < ApplicationRecord
  self.table_name = "Creative"
  self.inheritance_column = nil
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }

  enum :type, { feedback_button: "feedbackButton", banner: "banner", popup: "popup" }, validate: true
  enum :status, { draft: "draft", in_progress: "inProgress", paused: "paused", completed: "completed" }, default: :draft,
                                                                                                         validate: true
  enum :showOn, { page_view: "pageView", action: "action", creative: "creative" }, default: :page_view, validate: true

  validates :id, uniqueness: { scope: :workspaceId }
  validates :name, presence: true
  validates :content, exclusion: { in: [ nil ] }
  validates :styling, exclusion: { in: [ nil ] }

  belongs_to :workspace, foreign_key: "workspaceId", inverse_of: :creatives
  belongs_to :creator, class_name: "User", foreign_key: "createdBy", optional: true, inverse_of: :creatives
  belongs_to :survey, foreign_key: [ :surveyId, :workspaceId ], primary_key: [ :id, :workspaceId ], optional: true,
                      inverse_of: :creatives
  belongs_to :brand_kit, foreign_key: "brandKitId", optional: true, inverse_of: :creatives
  belongs_to :popup, class_name: "Creative", foreign_key: [ :popupId, :workspaceId ], primary_key: [ :id, :workspaceId ],
                     optional: true, inverse_of: :openers
  has_many :openers, class_name: "Creative", foreign_key: [ :popupId, :workspaceId ], primary_key: [ :id, :workspaceId ],
                     inverse_of: :popup, dependent: :restrict_with_error
  has_many :triggers, class_name: "CreativeTrigger", foreign_key: "creativeId", inverse_of: :creative,
                      dependent: :destroy
  has_many :languages, class_name: "CreativeLanguage", foreign_key: "creativeId", inverse_of: :creative,
                       dependent: :destroy
  has_many :daily_stats, class_name: "CreativeDailyStat", foreign_key: "creativeId", inverse_of: :creative,
                         dependent: :destroy
  has_many :daily_page_stats, class_name: "CreativeDailyPageStat", foreign_key: "creativeId", inverse_of: :creative,
                              dependent: :destroy
end
