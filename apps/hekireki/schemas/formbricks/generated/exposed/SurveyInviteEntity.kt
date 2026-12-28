package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * One entry to a link survey that is answered once (`GLOSSARY.md`, "Survey invite"; ADRs 0091, 0092).
 * Its link carries a random token and nothing else.
 *
 * The `survey_invite_status` trigger writes `status` from the timestamps on every insert and update, in
 * the statement that changes them (ADR 0115), so no writer sets it, the previous release's pods included.
 * The same trigger gives an invite inserted without a distribution its survey's Survey link.
 *
 * @property tokenHash - SHA-256 of the token, what an open finds the invite by
 * @property tokenEncrypted - the token encrypted with ENCRYPTION_KEY, so the same link can be returned again
 * @property embeddedData - the invite's Embedded Data, keyed by field name
 * @property externalReference - the caller's own ID for the occasion; at most one invite per survey
 */
class SurveyInviteEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, SurveyInviteEntity>(SurveyInviteTable)

    var createdAt by SurveyInviteTable.createdAt
    var updatedAt by SurveyInviteTable.updatedAt
    var survey by SurveyEntity referencedOn SurveyInviteTable.surveyId
    var surveyId by SurveyInviteTable.surveyId
    var workspace by WorkspaceEntity referencedOn SurveyInviteTable.workspaceId
    var workspaceId by SurveyInviteTable.workspaceId
    var tokenHash by SurveyInviteTable.tokenHash
    var tokenEncrypted by SurveyInviteTable.tokenEncrypted

    /** [SurveyInviteEmbeddedData] */
    var embeddedData by SurveyInviteTable.embeddedData
    var contact by ContactEntity optionalReferencedOn SurveyInviteTable.contactId
    var contactId by SurveyInviteTable.contactId
    var externalReference by SurveyInviteTable.externalReference
    var expiresAt by SurveyInviteTable.expiresAt
    var openedAt by SurveyInviteTable.openedAt
    var startedAt by SurveyInviteTable.startedAt
    var completedAt by SurveyInviteTable.completedAt
    var revokedAt by SurveyInviteTable.revokedAt
    var status by SurveyInviteTable.status
    var source by SurveyInviteTable.source1
    var workflow by WorkflowEntity optionalReferencedOn SurveyInviteTable.workflowId
    var workflowId by SurveyInviteTable.workflowId
    val response by ResponseEntity optionalBackReferencedOn ResponseTable.inviteId

    /**
     * The Link the invite belongs to (ADR 0116). Nullable for this release only: the previous release's
     * pods insert invites without one, and the trigger gives them the Survey link.
     */
    var distribution by DistributionEntity optionalReferencedOn SurveyInviteTable.distributionId
    var distributionId by SurveyInviteTable.distributionId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(SurveyInviteTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
