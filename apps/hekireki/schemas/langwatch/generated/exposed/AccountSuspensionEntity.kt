package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * One suspension of one person (account-suspension module, ADR-209): what it changed, so a rerun
 * finishes it and an unsuspend gives back exactly what it took. At most one open row per person
 * (a partial unique index in the migration).
 */
class AccountSuspensionEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, AccountSuspensionEntity>(AccountSuspensionTable)

    var userId by AccountSuspensionTable.userId

    /** suspending, active, failed (out of sweep retries), lifting or lifted. */
    var status by AccountSuspensionTable.status
    var reason by AccountSuspensionTable.reason

    /** Who ran it: { kind: "operator" | "agent", operatorUserId, requesterId?, requestId? }. */
    var actor by AccountSuspensionTable.actor

    /** The steps the last run could not finish; empty once every step is done. */
    var failedSteps by AccountSuspensionTable.failedSteps

    /** Sweep reruns since the last operator run; at 5 the suspension is failed. */
    var retries by AccountSuspensionTable.retries

    /** When the last run ended, or a sweep claimed a rerun. */
    var lastRunAt by AccountSuspensionTable.lastRunAt

    /** What the runs changed, summed. */
    var counts by AccountSuspensionTable.counts

    /** Organizations shared with another enabled member, left for a person. */
    var needsHuman by AccountSuspensionTable.needsHuman

    /** Whether the account was already retired before the suspension, so a lift leaves it so. */
    var wasDeactivated by AccountSuspensionTable.wasDeactivated

    /** Memberships this suspension disabled, written before each change; a lift re-enables these. */
    var disabledOrganizationIds by AccountSuspensionTable.disabledOrganizationIds

    /** Projects whose workflow runners this suspension stopped. */
    var stoppedProjectIds by AccountSuspensionTable.stoppedProjectIds
    var suspendedAt by AccountSuspensionTable.suspendedAt
    var updatedAt by AccountSuspensionTable.updatedAt
    var liftedAt by AccountSuspensionTable.liftedAt
    var liftedByUserId by AccountSuspensionTable.liftedByUserId
    var liftReason by AccountSuspensionTable.liftReason

    /** The lift attempt that may finish the row; a newer attempt overtakes it (ADR-209). */
    var liftAttemptId by AccountSuspensionTable.liftAttemptId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(AccountSuspensionTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
