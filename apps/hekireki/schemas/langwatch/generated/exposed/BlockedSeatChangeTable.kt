package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import org.jetbrains.exposed.v1.json.jsonb
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * A seat change billing refused because the organization held two live subscriptions,
 * kept until the admin who tried is told once that billing works again.
 */
object BlockedSeatChangeTable : IdTable<String>("\"BlockedSeatChange\"") {
    override val id = text("id").clientDefault { nanoid(21) }.entityId()
    val organizationId = text("organizationId")
    val userId = text("userId")

    /** What was tried: { kind: "role_change", memberName, role } or { kind: "seat_purchase", seats }. */
    val attempt = jsonb<String>("attempt", { it }, { it })

    /** The seats the change needs beyond the plan's current ones. */
    val seats = integer("seats")
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }

    /** When the admin was emailed; null while the change still waits. */
    val notifiedAt = pgTimestamp("notifiedAt", 3).nullable()
    override val primaryKey = PrimaryKey(id, name = "\"BlockedSeatChange_pkey\"")

    init {
        index("\"BlockedSeatChange_organizationId_idx\"", false, organizationId)
    }
}
