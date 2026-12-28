package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * A feedback button, a banner or a Pop-up. Opens at most one Destination: a survey (`surveyId`), a link
 * (`linkUrl`) or, for a feedback button or a banner, a Pop-up (`popupId`), never more than one.
 *
 * @property type - Fixed at creation.
 * @property content - Per-type JSON (`FeedbackButtonContent` / `BannerContent` / `PopupContent` in the v3 spec), texts keyed by locale code.
 * @property styling - Per-type JSON (`FeedbackButtonStyling` / `BannerStyling` / `PopupStyling` in the v3 spec). A Pop-up's kit is `brandKitId`, not part of the JSON.
 * @property survey - The Destination survey, in the same workspace by construction of the composite key. For a Pop-up: the survey its Survey item holds, or the one its Button opens.
 * @property brandKit - The brand kit a Pop-up wears (ADR 0109); `null` for the other types.
 * @property popup - The Pop-up a feedback button or a banner opens, in the same workspace by construction of the composite key.
 * @property delaySeconds - A Pop-up's delay before it shows; `null` or 0 is none. Pop-ups only.
 * @property showConditions - Show when (`ZShowConditions`, shared with surveys); null always shows.
 * @property autoSelectLanguage - The browser's language picks the texts' language when the site sets none; null (never chosen, as on Survey) is off.
 */
class CreativeEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, CreativeEntity>(CreativeTable)

    var createdAt by CreativeTable.createdAt
    var updatedAt by CreativeTable.updatedAt
    var name by CreativeTable.name
    var type by CreativeTable.type
    var status by CreativeTable.status
    var publishedAt by CreativeTable.publishedAt
    var archivedAt by CreativeTable.archivedAt
    var workspace by WorkspaceEntity referencedOn CreativeTable.workspaceId
    var workspaceId by CreativeTable.workspaceId
    var creator by UserEntity optionalReferencedOn CreativeTable.createdBy
    var createdBy by CreativeTable.createdBy
    var content by CreativeTable.content
    var styling by CreativeTable.styling
    var surveyId by CreativeTable.surveyId
    var linkUrl by CreativeTable.linkUrl
    var brandKit by BrandKitEntity optionalReferencedOn CreativeTable.brandKitId
    var brandKitId by CreativeTable.brandKitId
    var popupId by CreativeTable.popupId
    var delaySeconds by CreativeTable.delaySeconds
    var showOn by CreativeTable.showOn
    var showConditions by CreativeTable.showConditions
    var displayPercentage by CreativeTable.displayPercentage
    var startAt by CreativeTable.startAt
    var endAt by CreativeTable.endAt
    var autoSelectLanguage by CreativeTable.autoSelectLanguage
    val triggers by CreativeTriggerEntity referrersOn CreativeTriggerTable.creativeId
    val languages by CreativeLanguageEntity referrersOn CreativeLanguageTable.creativeId
    val dailyStats by CreativeDailyStatEntity referrersOn CreativeDailyStatTable.creativeId
    val dailyPageStats by CreativeDailyPageStatEntity referrersOn CreativeDailyPageStatTable.creativeId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(CreativeTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
