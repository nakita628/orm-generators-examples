package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * An organization's move between ClickHouse servers, owned by process-stores: one row per
 * organization that ever moved. Which server serves it is `Organization.privateClickHouseLabel`.
 * Spec: specs/private-dataplane/clickhouse-live-switch.feature.
 */
object ClickHouseServerMoveTable : IdTable<String>("\"ClickHouseServerMove\"") {
    override val id = text("organizationId").entityId()

    /** The label of the staged route the organization moves to or back from. */
    val label = text("label")

    /** Grows with every change, so a process reports exactly the state it follows. */
    val number = integer("number")

    /** open | held */
    val phase = text("phase")

    /** When the hold began, and when any reader opens it again unless its driver renews it. */
    val heldSince = pgTimestamp("heldSince", 3).nullable()
    val heldUntil = pgTimestamp("heldUntil", 3).nullable()

    /** The database of aliases its writes go through; null while no move is prepared. */
    val writeDatabase = text("writeDatabase").nullable()

    /** On a managed server, which has no alias tables: the role its writes name instead. */
    val writeRole = text("writeRole").nullable()

    /** The role its writes name once a hold ran out, while the user's default role is closed. */
    val returnRole = text("returnRole").nullable()

    /** out | back: the way `copiedSince` was copied, kept when a move is undone; null once switched. */
    val direction = text("direction").nullable()

    /** Why the state last changed, for the operator who reads it. */
    val note = text("note").nullable()

    /** Every row written before this is on the other server; null until a full copy ended. */
    val copiedSince = pgTimestamp("copiedSince", 3).nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updatedAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"ClickHouseServerMove_pkey\"")
}
