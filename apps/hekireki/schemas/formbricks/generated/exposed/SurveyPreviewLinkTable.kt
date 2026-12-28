package formbricks.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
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
object SurveyPreviewLinkTable : IdTable<String>("\"SurveyPreviewLink\"") {
    override val id =
        text("surveyId")
            .references(
                SurveyTable.id,
                onDelete = ReferenceOption.CASCADE,
                onUpdate = ReferenceOption.CASCADE,
                fkName = "\"SurveyPreviewLink_surveyId_fkey\"",
            ).entityId()
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updated_at", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val enabled = bool("enabled")
    val tokenHash = text("tokenHash").uniqueIndex("\"SurveyPreviewLink_tokenHash_key\"")
    val tokenEncrypted = text("tokenEncrypted")
    override val primaryKey = PrimaryKey(id, name = "\"SurveyPreviewLink_pkey\"")
}
