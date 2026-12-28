package plunk.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import org.jetbrains.exposed.v1.json.jsonb
import java.time.Instant
import java.time.temporal.ChronoUnit
import java.util.UUID

object EmailTable : IdTable<String>("emails") {
    override val id = text("id").clientDefault { UUID.randomUUID().toString() }.entityId()
    val contactId =
        reference(
            "contactId",
            ContactTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"emails_contactId_fkey\"",
        )
    val toName = text("toName").nullable()
    val subject = text("subject")
    val body = text("body")
    val from = text("from")
    val fromName = text("fromName").nullable()
    val replyTo = text("replyTo").nullable()
    val headers = jsonb<String>("headers", { it }, { it }).nullable()
    val attachments = jsonb<String>("attachments", { it }, { it }).nullable()
    val messageId = text("messageId").nullable().uniqueIndex("\"emails_messageId_key\"")
    val sourceType = pgEnum("sourceType", "\"EmailSourceType\"", EmailSourceType.entries, EmailSourceType::dbName)
    val templateId =
        optReference(
            "templateId",
            TemplateTable,
            onDelete = ReferenceOption.SET_NULL,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"emails_templateId_fkey\"",
        )
    val campaignId =
        optReference(
            "campaignId",
            CampaignTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"emails_campaignId_fkey\"",
        )
    val workflowExecutionId =
        optReference(
            "workflowExecutionId",
            WorkflowExecutionTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"emails_workflowExecutionId_fkey\"",
        )
    val workflowStepExecutionId =
        optReference(
            "workflowStepExecutionId",
            WorkflowStepExecutionTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"emails_workflowStepExecutionId_fkey\"",
        )

    /**
     * The `tracking` field of the `POST /v1/send` call that created this email. Null leaves the
     * decision to the template (or campaign), then the project's TrackingMode.
     */
    val trackingOverride = bool("trackingOverride").nullable()

    /**
     * Whether this email went out with open and click tracking, stamped when SES accepts it, so
     * later setting changes do not rewrite history. Null until it is sent, and for emails sent
     * before this was recorded; reports count those as tracked.
     */
    val tracked = bool("tracked").nullable()
    val status = pgEnum("status", "\"EmailStatus\"", EmailStatus.entries, EmailStatus::dbName).default(EmailStatus.PENDING)

    /**
     * When a transactional email sent with `delivery.at` is due. Only meaningful while the
     * status is SCHEDULED; the delayed queue job is the timer and the scheduled-email sweep
     * re-queues any row still SCHEDULED past this time. The partial index on SCHEDULED rows
     * is built by the background index builder, not a migration (see background-index-builder.ts).
     */
    val scheduledFor = pgTimestamp("scheduledFor", 3).nullable()
    val sentAt = pgTimestamp("sentAt", 3).nullable()
    val deliveredAt = pgTimestamp("deliveredAt", 3).nullable()
    val openedAt = pgTimestamp("openedAt", 3).nullable()
    val clickedAt = pgTimestamp("clickedAt", 3).nullable()
    val bouncedAt = pgTimestamp("bouncedAt", 3).nullable()
    val complainedAt = pgTimestamp("complainedAt", 3).nullable()

    /**
     * When the recipient opted out from this email (unsubscribe or snooze). Only set for
     * opt-outs attributed to a campaign email and counted in `Campaign.unsubscribedCount`,
     * in the same transaction, so the stamped rows are the list behind that figure. Indexed
     * by a partial index built in the background (see background-index-builder.ts).
     */
    val unsubscribedAt = pgTimestamp("unsubscribedAt", 3).nullable()
    val opens = integer("opens").default(0)
    val clicks = integer("clicks").default(0)

    /**
     * The address handed to SES belonged to the mailbox simulator
     * (`@simulator.amazonses.com`), stamped at send time from the address actually used --
     * which is the recipient override when one is set, not necessarily `contact.email`.
     *
     * AWS itself excludes simulator mail from bounce rates, complaint rates, sending quotas
     * and reputation metrics, so Plunk's security rates exclude it from both the numerator
     * and the denominator. The events themselves are untouched: the webhook fires, the
     * activity feed shows the bounce, the contact is still suppressed.
     */
    val simulated = bool("simulated").default(false)
    val error = text("error").nullable()

    /**
     * The API key behind a transactional send (`/v1/send` or SMTP). No foreign key: key rows are
     * never deleted. Not indexed yet.
     */
    val apiKeyId = text("apiKeyId").nullable()
    val projectId =
        reference(
            "projectId",
            ProjectTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"emails_projectId_fkey\"",
        )
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updatedAt", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "emails_pkey")

    init {
        index("\"emails_projectId_contactId_idx\"", false, projectId, contactId)
        index("\"emails_contactId_idx\"", false, contactId)
        index("\"emails_campaignId_idx\"", false, campaignId)
        index("\"emails_campaignId_status_idx\"", false, campaignId, status)
        index("\"emails_workflowExecutionId_idx\"", false, workflowExecutionId)
        index("\"emails_workflowStepExecutionId_idx\"", false, workflowStepExecutionId)
        index("emails_status_idx", false, status)
        index("\"emails_createdAt_idx\"", false, createdAt)
        index("\"emails_projectId_sourceType_createdAt_idx\"", false, projectId, sourceType, createdAt)
        index("\"emails_contactId_openedAt_idx\"", false, contactId, openedAt)
        index("\"emails_contactId_clickedAt_idx\"", false, contactId, clickedAt)
        index("\"emails_contactId_bouncedAt_idx\"", false, contactId, bouncedAt)
        index("\"emails_contactId_complainedAt_idx\"", false, contactId, complainedAt)
    }
}
