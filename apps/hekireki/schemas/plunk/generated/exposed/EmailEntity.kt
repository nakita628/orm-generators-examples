package plunk.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

class EmailEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, EmailEntity>(EmailTable)

    var contact by ContactEntity referencedOn EmailTable.contactId
    var contactId by EmailTable.contactId
    var toName by EmailTable.toName
    var subject by EmailTable.subject
    var body by EmailTable.body
    var from by EmailTable.from
    var fromName by EmailTable.fromName
    var replyTo by EmailTable.replyTo
    var headers by EmailTable.headers
    var attachments by EmailTable.attachments
    var messageId by EmailTable.messageId
    var sourceType by EmailTable.sourceType
    var template by TemplateEntity optionalReferencedOn EmailTable.templateId
    var templateId by EmailTable.templateId
    var campaign by CampaignEntity optionalReferencedOn EmailTable.campaignId
    var campaignId by EmailTable.campaignId
    var workflowExecution by WorkflowExecutionEntity optionalReferencedOn EmailTable.workflowExecutionId
    var workflowExecutionId by EmailTable.workflowExecutionId
    var workflowStepExecution by WorkflowStepExecutionEntity optionalReferencedOn EmailTable.workflowStepExecutionId
    var workflowStepExecutionId by EmailTable.workflowStepExecutionId

    /**
     * The `tracking` field of the `POST /v1/send` call that created this email. Null leaves the
     * decision to the template (or campaign), then the project's TrackingMode.
     */
    var trackingOverride by EmailTable.trackingOverride

    /**
     * Whether this email went out with open and click tracking, stamped when SES accepts it, so
     * later setting changes do not rewrite history. Null until it is sent, and for emails sent
     * before this was recorded; reports count those as tracked.
     */
    var tracked by EmailTable.tracked
    var status by EmailTable.status

    /**
     * When a transactional email sent with `delivery.at` is due. Only meaningful while the
     * status is SCHEDULED; the delayed queue job is the timer and the scheduled-email sweep
     * re-queues any row still SCHEDULED past this time. The partial index on SCHEDULED rows
     * is built by the background index builder, not a migration (see background-index-builder.ts).
     */
    var scheduledFor by EmailTable.scheduledFor
    var sentAt by EmailTable.sentAt
    var deliveredAt by EmailTable.deliveredAt
    var openedAt by EmailTable.openedAt
    var clickedAt by EmailTable.clickedAt
    var bouncedAt by EmailTable.bouncedAt
    var complainedAt by EmailTable.complainedAt

    /**
     * When the recipient opted out from this email (unsubscribe or snooze). Only set for
     * opt-outs attributed to a campaign email and counted in `Campaign.unsubscribedCount`,
     * in the same transaction, so the stamped rows are the list behind that figure. Indexed
     * by a partial index built in the background (see background-index-builder.ts).
     */
    var unsubscribedAt by EmailTable.unsubscribedAt
    var opens by EmailTable.opens
    var clicks by EmailTable.clicks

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
    var simulated by EmailTable.simulated
    var error by EmailTable.error

    /**
     * The API key behind a transactional send (`/v1/send` or SMTP). No foreign key: key rows are
     * never deleted. Not indexed yet.
     */
    var apiKeyId by EmailTable.apiKeyId
    var project by ProjectEntity referencedOn EmailTable.projectId
    var projectId by EmailTable.projectId
    val events by EventEntity optionalReferrersOn EventTable.emailId
    var createdAt by EmailTable.createdAt
    var updatedAt by EmailTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(EmailTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
