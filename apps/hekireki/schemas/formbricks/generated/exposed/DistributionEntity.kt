package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * One way a link survey is shared, with its own link (`/s/{id}`, ADR 0114), settings and numbers.
 *
 * Every link survey has exactly one Survey link (`isSurveyLink`), which keeps the address `/s/{surveyId}`
 * and can't be archived or deleted. The `distribution_survey_link` trigger on "Survey" creates it when a
 * link survey is inserted or switched to link, and copies the survey's link settings onto it whenever they
 * change, so every writer (the app, seeds, the previous release's pods) keeps it in step. At most one per
 * survey is enforced by the partial unique index "Distribution_surveyId_survey_link_key" (migration only:
 * `@@unique` has no `where`).
 *
 * @property access - "Only people with an invite" replaces the survey's `singleUse.enabled`
 * @property pin - stored as the survey's was: four digits, plain text, never sent to the browser
 * @property slug - the pretty URL, unique instance-wide
 * @property config - type-specific settings
 */
class DistributionEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, DistributionEntity>(DistributionTable)

    var createdAt by DistributionTable.createdAt
    var updatedAt by DistributionTable.updatedAt
    var name by DistributionTable.name
    var type by DistributionTable.type
    var status by DistributionTable.status
    var isSurveyLink by DistributionTable.isSurveyLink
    var surveyId by DistributionTable.surveyId
    var workspace by WorkspaceEntity referencedOn DistributionTable.workspaceId
    var workspaceId by DistributionTable.workspaceId
    var access by DistributionTable.access
    var pin by DistributionTable.pin
    var isVerifyEmailEnabled by DistributionTable.isVerifyEmailEnabled

    /** [SurveyRecaptcha] */
    var recaptcha by DistributionTable.recaptcha

    /** [SurveyLinkMetadata] */
    var metadata by DistributionTable.metadata
    var slug by DistributionTable.slug
    var config by DistributionTable.config
    val responses by ResponseEntity optionalReferrersOn ResponseTable.distributionId
    val displays by DisplayEntity optionalReferrersOn DisplayTable.distributionId
    val invites by SurveyInviteEntity optionalReferrersOn SurveyInviteTable.distributionId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(DistributionTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
