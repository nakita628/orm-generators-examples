package postiz.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit
import java.util.UUID

object AutomationOptOutTable : IdTable<String>("\"AutomationOptOut\"") {
    override val id = text("id").clientDefault { UUID.randomUUID().toString() }.entityId()
    val platform = text("platform")
    val accountId = text("accountId")
    val senderId = text("senderId")
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"AutomationOptOut_pkey\"")

    init {
        uniqueIndex("\"AutomationOptOut_platform_accountId_senderId_key\"", platform, accountId, senderId)
    }
}
