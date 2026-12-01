package langwatch.models

import org.jetbrains.exposed.v1.core.TextColumnType
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/** The trail: one row per call a staff session made, written before its handler ran. */
object StaffAccessEventTable : IdTable<String>("\"StaffAccessEvent\"") {
    override val id = text("id").entityId()
    val requestId = text("requestId")
    val at = pgTimestamp("at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val method = text("method")
    val path = text("path")
    val operation = text("operation")

    /** The ops function called, its input as JSON, and how many rows it answered. */
    val functionName = text("functionName").nullable()
    val functionInput = text("functionInput").nullable()
    val rowCount = integer("rowCount").nullable()
    val permissions = array("permissions", TextColumnType()).nullable()
    val organizationId = text("organizationId").nullable()
    val projectId = text("projectId").nullable()
    val status = integer("status").nullable()
    val errorCode = text("errorCode").nullable()
    val durationMs = integer("durationMs").nullable()
    val ipAddress = text("ipAddress").nullable()
    val userAgent = text("userAgent").nullable()
    override val primaryKey = PrimaryKey(id, name = "\"StaffAccessEvent_pkey\"")

    init {
        index("\"StaffAccessEvent_requestId_at_idx\"", false, requestId, at)
    }
}
