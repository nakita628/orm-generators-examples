package teable.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * Durable ownership evidence for one in-flight v1 provisioning attempt.
 * A stale row is the only proof the reconciler accepts that the writer which
 * left a resource `pending` is gone; a `pending` resource without one has an
 * unknown owner and is never converged automatically.
 */
object ProvisionAttemptTable : CompositeIdTable("provision_attempt") {
    val resourceType = text("resource_type").entityId()
    val resourceId = text("resource_id").entityId()
    val baseId = text("base_id").nullable()
    val attemptId = text("attempt_id")
    val owner = text("owner")
    val startedTime = pgTimestamptz("started_time", 6).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val heartbeatTime =
        pgTimestamptz("heartbeat_time", 6).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(resourceType, resourceId, name = "provision_attempt_pkey")

    init {
        index("provision_attempt_started_time_idx", false, startedTime)
    }
}
