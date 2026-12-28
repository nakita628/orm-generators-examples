package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * Records when a survey is shown to a user.
 * Tracks survey display history and response status.
 *
 * @property id - Unique identifier for the display event
 * @property survey - The survey that was displayed
 * @property contact - The contact who saw the survey
 * @property response - The associated response if one exists
 * @property creativeId - The creative that opened the survey. No foreign key, so the record survives the creative's deletion.
 */
class DisplayEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, DisplayEntity>(DisplayTable)

    var createdAt by DisplayTable.createdAt
    var updatedAt by DisplayTable.updatedAt
    var survey by SurveyEntity referencedOn DisplayTable.surveyId
    var surveyId by DisplayTable.surveyId
    var contact by ContactEntity optionalReferencedOn DisplayTable.contactId
    var contactId by DisplayTable.contactId
    val response by ResponseEntity optionalBackReferencedOn ResponseTable.displayId
    var creativeId by DisplayTable.creativeId

    /**
     * The distribution whose link showed the survey (ADR 0113): its opens. Cleared when the distribution
     * is deleted. Omitted from reads without a `select` (PRISMA_GLOBAL_OMIT).
     */
    var distribution by DistributionEntity optionalReferencedOn DisplayTable.distributionId
    var distributionId by DisplayTable.distributionId

    /**
     * The `source` link parameter of the link that showed the survey, kept only with a distribution: a
     * Social post's network, so its opens split by network like its responses (`meta.source`). Null on
     * opens from before it was kept. Omitted from reads without a `select` (PRISMA_GLOBAL_OMIT).
     */
    var source by DisplayTable.source1

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(DisplayTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
