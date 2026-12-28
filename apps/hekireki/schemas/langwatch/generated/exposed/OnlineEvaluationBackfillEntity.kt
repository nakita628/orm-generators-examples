package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * One backfill of an online evaluation over the traces a project already stores: where it stands,
 * what it counted and spent, and how it ended (ADR-277).
 */
class OnlineEvaluationBackfillEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, OnlineEvaluationBackfillEntity>(OnlineEvaluationBackfillTable)

    var projectId by OnlineEvaluationBackfillTable.projectId
    var monitorId by OnlineEvaluationBackfillTable.monitorId

    /** The evaluation while the backfill runs, null once it ended: one runs per evaluation at a time */
    var runningMonitorId by OnlineEvaluationBackfillTable.runningMonitorId

    /** The evaluator version that judges, null for an evaluation with no saved evaluator */
    var evaluatorVersion by OnlineEvaluationBackfillTable.evaluatorVersion

    /** The evaluation's updatedAt when the backfill started; an edit since stops it */
    var monitorRevision by OnlineEvaluationBackfillTable.monitorRevision
    var fromAt by OnlineEvaluationBackfillTable.fromAt
    var toAt by OnlineEvaluationBackfillTable.toAt

    /** running, done or stopped */
    var status by OnlineEvaluationBackfillTable.status

    /** user, amount, budget, changed, errors, limit, not_enabled, off, removed or stalled */
    var stopReason by OnlineEvaluationBackfillTable.stopReason

    /** The budget that stopped it by name, or the last error after 50 in a row */
    var stopDetail by OnlineEvaluationBackfillTable.stopDetail

    /** The last trace read, newest first; null before the first page */
    var cursorAt by OnlineEvaluationBackfillTable.cursorAt
    var cursorTraceId by OnlineEvaluationBackfillTable.cursorTraceId

    /** Every page was read; it ends once the sent traces settled */
    var readAll by OnlineEvaluationBackfillTable.readAll

    /** How many traces the preview said it would judge */
    var expected by OnlineEvaluationBackfillTable.expected
    var checked by OnlineEvaluationBackfillTable.checked
    var matched by OnlineEvaluationBackfillTable.matched
    var alreadyJudged by OnlineEvaluationBackfillTable.alreadyJudged
    var sent by OnlineEvaluationBackfillTable.sent
    var judged by OnlineEvaluationBackfillTable.judged
    var skipped by OnlineEvaluationBackfillTable.skipped
    var failed by OnlineEvaluationBackfillTable.failed
    var errorStreak by OnlineEvaluationBackfillTable.errorStreak
    var spentUsd by OnlineEvaluationBackfillTable.spentUsd

    /** The most it spends; null only for an evaluation that pays no judge */
    var limitUsd by OnlineEvaluationBackfillTable.limitUsd
    var createdById by OnlineEvaluationBackfillTable.createdById
    var createdAt by OnlineEvaluationBackfillTable.createdAt

    /** When a page was read or a trace settled last */
    var progressedAt by OnlineEvaluationBackfillTable.progressedAt
    var finishedAt by OnlineEvaluationBackfillTable.finishedAt
}
