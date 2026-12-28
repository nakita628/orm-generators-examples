package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * Stores a user's response to a survey, including their answers and metadata.
 * Each response is linked to a specific survey and optionally to a contact.
 *
 * @property id - Unique identifier for the response
 * @property finished - Whether the survey was completed
 * @property survey - The associated survey
 * @property contact - The optional contact who provided the response
 * @property data - JSON object containing the actual response data
 * @property variables - Custom variables used in the response
 * @property ttc - Time to completion metrics
 * @property meta - Additional metadata about the response
 */
class ResponseEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, ResponseEntity>(ResponseTable)

    var createdAt by ResponseTable.createdAt
    var updatedAt by ResponseTable.updatedAt
    var finished by ResponseTable.finished
    var survey by SurveyEntity referencedOn ResponseTable.surveyId
    var surveyId by ResponseTable.surveyId
    var contact by ContactEntity optionalReferencedOn ResponseTable.contactId
    var contactId by ResponseTable.contactId
    var endingId by ResponseTable.endingId

    /** [ResponseData] */
    var data by ResponseTable.data

    /** [ResponseVariables] */
    var variables by ResponseTable.variables

    /** [ResponseTtc] */
    var ttc by ResponseTable.ttc

    /** [ResponseMeta] */
    var meta by ResponseTable.meta

    /**
     * Why a value in `data` will not read back as its declared Embedded Data type — a failed coercion
     * or a truncated oversize value (ENG-1845). Server-computed on every ingest and never accepted
     * from the client. Null means no ingest boundary has written it, which is not the same claim as
     * an empty list: without this column a wrong-typed value is indistinguishable from an absent one,
     * and surfacing that in the UI (v2) would have nothing to read.
     * [ResponseIngestFlags]
     */
    var ingestFlags by ResponseTable.ingestFlags

    /**
     * What the Cal.com elements reported when the respondent booked, `{ [Question ID]: booking }`. `data`
     * keeps the string "booked" for those questions, so this column is purely additive: it is omitted from
     * every read without a `select` (`PRISMA_GLOBAL_OMIT`), and only the webhook body (as
     * `calBookingsByQuestionId`) and `/api/v3/responses` read it. Server-derived from the incoming `data`,
     * never accepted as a field of its own.
     * [ResponseCalBookings]
     */
    var calBookings by ResponseTable.calBookings

    /**
     * A reviewer's verdict on the response; null means none. `lowQuality` hides it from the Analysis
     * export by default and from Feedback Records, and nothing else: it is never deleted and every
     * count, list, webhook and integration still includes it (ENG-6780).
     */
    var outcome by ResponseTable.outcome

    /**
     * What the respondent was not shown (ENG-6936, ADR 0029): the blocks and elements a show-if kept
     * from them, and per element its options, matrix rows and columns, by stable ids. Written by the
     * survey while they answer; null means unknown (older responses and bundles), read as before.
     * Omitted from reads without a `select` (PRISMA_GLOBAL_OMIT), so it never reaches a v1/v2 payload,
     * webhook or integration.
     * [ResponseNotShown]
     */
    var notShown by ResponseTable.notShown
    val tags by TagsOnResponsesEntity referrersOn TagsOnResponsesTable.responseId
    val quotaLinks by ResponseQuotaLinkEntity referrersOn ResponseQuotaLinkTable.responseId

    /** [ResponseContactAttributes] */
    var contactAttributes by ResponseTable.contactAttributes
    var singleUseId by ResponseTable.singleUseId
    var language by ResponseTable.language
    var displayId by ResponseTable.displayId
    var display by DisplayEntity optionalReferencedOn ResponseTable.displayId
    val workflowRuns by WorkflowRunEntity optionalReferrersOn WorkflowRunTable.responseId

    /**
     * The survey invite whose link created this response (ADR 0094). Set only by the server, never from
     * API or browser input. Unique, so an invite is answered once; the response goes when its invite
     * does. Omitted from reads without a `select` (PRISMA_GLOBAL_OMIT): no response payload carries it yet.
     * Its unique index is built concurrently in a migration of its own.
     */
    var inviteId by ResponseTable.inviteId
    var invite by SurveyInviteEntity optionalReferencedOn ResponseTable.inviteId

    /**
     * The distribution whose link the response came through (ADR 0113). Set by the server after it checks
     * the distribution; null on app surveys, and on a link survey's responses from before the backfill,
     * which count under its Survey link. `NoAction` blocks deleting a distribution that has responses,
     * but, checked at the end of the statement, lets a survey or workspace delete remove both. Omitted
     * from reads without a `select` (PRISMA_GLOBAL_OMIT). Its index is in ONLINE_INDEXES.
     */
    var distributionId by ResponseTable.distributionId
    var distribution by DistributionEntity optionalReferencedOn ResponseTable.distributionId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(ResponseTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
