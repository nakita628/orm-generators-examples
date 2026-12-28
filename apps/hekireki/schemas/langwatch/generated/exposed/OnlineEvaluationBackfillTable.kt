package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable

/**
 * One backfill of an online evaluation over the traces a project already stores: where it stands,
 * what it counted and spent, and how it ended (ADR-277).
 */
object OnlineEvaluationBackfillTable : IdTable<String>("\"OnlineEvaluationBackfill\"") {
    override val id = text("id").entityId()
    val projectId = text("projectId")
    val monitorId = text("monitorId")

    /** The evaluation while the backfill runs, null once it ended: one runs per evaluation at a time */
    val runningMonitorId = text("runningMonitorId").nullable().uniqueIndex("\"OnlineEvaluationBackfill_runningMonitorId_key\"")

    /** The evaluator version that judges, null for an evaluation with no saved evaluator */
    val evaluatorVersion = integer("evaluatorVersion").nullable()

    /** The evaluation's updatedAt when the backfill started; an edit since stops it */
    val monitorRevision = pgTimestamp("monitorRevision", 3)
    val fromAt = pgTimestamp("fromAt", 3)
    val toAt = pgTimestamp("toAt", 3)

    /** running, done or stopped */
    val status = text("status")

    /** user, amount, budget, changed, errors, limit, not_enabled, off, removed or stalled */
    val stopReason = text("stopReason").nullable()

    /** The budget that stopped it by name, or the last error after 50 in a row */
    val stopDetail = text("stopDetail").nullable()

    /** The last trace read, newest first; null before the first page */
    val cursorAt = pgTimestamp("cursorAt", 3).nullable()
    val cursorTraceId = text("cursorTraceId").nullable()

    /** Every page was read; it ends once the sent traces settled */
    val readAll = bool("readAll").default(false)

    /** How many traces the preview said it would judge */
    val expected = integer("expected").default(0)
    val checked = integer("checked").default(0)
    val matched = integer("matched").default(0)
    val alreadyJudged = integer("alreadyJudged").default(0)
    val sent = integer("sent").default(0)
    val judged = integer("judged").default(0)
    val skipped = integer("skipped").default(0)
    val failed = integer("failed").default(0)
    val errorStreak = integer("errorStreak").default(0)
    val spentUsd = double("spentUsd").default(0.0)

    /** The most it spends; null only for an evaluation that pays no judge */
    val limitUsd = double("limitUsd").nullable()
    val createdById = text("createdById").nullable()
    val createdAt = pgTimestamp("createdAt", 3)

    /** When a page was read or a trace settled last */
    val progressedAt = pgTimestamp("progressedAt", 3)
    val finishedAt = pgTimestamp("finishedAt", 3).nullable()
    override val primaryKey = PrimaryKey(id, name = "\"OnlineEvaluationBackfill_pkey\"")

    init {
        index("\"OnlineEvaluationBackfill_projectId_monitorId_createdAt_idx\"", false, projectId, monitorId, createdAt)
    }
}
