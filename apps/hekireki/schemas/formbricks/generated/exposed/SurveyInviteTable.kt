package formbricks.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import org.jetbrains.exposed.v1.json.jsonb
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
object SurveyInviteTable : IdTable<String>("\"SurveyInvite\"") {
    override val id = text("id").clientDefault { CUID.randomCUID2().toString() }.entityId()
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updated_at", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val surveyId =
        reference(
            "surveyId",
            SurveyTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"SurveyInvite_surveyId_fkey\"",
        )
    val workspaceId =
        reference(
            "workspaceId",
            WorkspaceTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"SurveyInvite_workspaceId_fkey\"",
        )
    val tokenHash = text("tokenHash").uniqueIndex("\"SurveyInvite_tokenHash_key\"")
    val tokenEncrypted = text("tokenEncrypted")

    /** [SurveyInviteEmbeddedData] */
    val embeddedData = jsonb<String>("embeddedData", { it }, { it }).default("{}")
    val contactId =
        optReference(
            "contactId",
            ContactTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"SurveyInvite_contactId_fkey\"",
        )
    val externalReference = text("externalReference").nullable()
    val expiresAt = pgTimestamp("expiresAt", 3).nullable()
    val openedAt = pgTimestamp("openedAt", 3).nullable()
    val startedAt = pgTimestamp("startedAt", 3).nullable()
    val completedAt = pgTimestamp("completedAt", 3).nullable()
    val revokedAt = pgTimestamp("revokedAt", 3).nullable()
    val status =
        pgEnum("status", "\"SurveyInviteStatus\"", SurveyInviteStatus.entries, SurveyInviteStatus::dbName).default(
            SurveyInviteStatus.CREATED,
        )
    val source1 = pgEnum("source", "\"SurveyInviteSource\"", SurveyInviteSource.entries, SurveyInviteSource::dbName)
    val workflowId =
        optReference(
            "workflowId",
            WorkflowTable,
            onDelete = ReferenceOption.SET_NULL,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"SurveyInvite_workflowId_fkey\"",
        )
    val distributionId =
        optReference(
            "distributionId",
            DistributionTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"SurveyInvite_distributionId_fkey\"",
        )
    override val primaryKey = PrimaryKey(id, name = "\"SurveyInvite_pkey\"")

    init {
        index("\"SurveyInvite_surveyId_created_at_id_idx\"", false, surveyId, createdAt, id)
        index("\"SurveyInvite_contactId_created_at_idx\"", false, contactId, createdAt)
        index("\"SurveyInvite_workflowId_idx\"", false, workflowId)
        index("\"SurveyInvite_workspaceId_idx\"", false, workspaceId)
        index("\"SurveyInvite_distributionId_created_at_id_idx\"", false, distributionId, createdAt, id)
        index("\"SurveyInvite_distributionId_status_created_at_id_idx\"", false, distributionId, status, createdAt, id)
        uniqueIndex("\"SurveyInvite_surveyId_externalReference_key\"", surveyId, externalReference)
    }
}
