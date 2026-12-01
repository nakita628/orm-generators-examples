package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.CompositeIdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/** Ingestion batches refused for the plan limit, one row per project and UTC day, owned by trace. */
object TracePlanLimitRefusalTable : CompositeIdTable("\"TracePlanLimitRefusal\"") {
    val projectId = text("projectId").entityId()
    val day = pgDate("day").entityId()
    val refusals = integer("refusals").default(0)
    val updatedAt = pgTimestamp("updatedAt", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(projectId, day, name = "\"TracePlanLimitRefusal_pkey\"")
}
