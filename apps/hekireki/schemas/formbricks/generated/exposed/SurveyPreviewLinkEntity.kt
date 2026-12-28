package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * A survey's one preview link (`GLOSSARY.md`, "Preview link"; ADR 0120). The row is made the first time the
 * link is turned on; a survey without one has its link off. A table of its own, so no read, copy or export
 * of a survey carries the token.
 *
 * @property enabled - Whether the link is on. Turning it off keeps the token for the next time
 * @property tokenHash - SHA-256 of the token, what an open finds the survey by
 * @property tokenEncrypted - the token encrypted with ENCRYPTION_KEY, so the same link can be returned again
 */
class SurveyPreviewLinkEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, SurveyPreviewLinkEntity>(SurveyPreviewLinkTable)

    val survey by SurveyEntity referencedOn SurveyPreviewLinkTable.id
    var createdAt by SurveyPreviewLinkTable.createdAt
    var updatedAt by SurveyPreviewLinkTable.updatedAt
    var enabled by SurveyPreviewLinkTable.enabled
    var tokenHash by SurveyPreviewLinkTable.tokenHash
    var tokenEncrypted by SurveyPreviewLinkTable.tokenEncrypted

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(SurveyPreviewLinkTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
