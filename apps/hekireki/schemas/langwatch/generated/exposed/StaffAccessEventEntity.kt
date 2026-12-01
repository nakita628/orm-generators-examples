package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/** The trail: one row per call a staff session made, written before its handler ran. */
class StaffAccessEventEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, StaffAccessEventEntity>(StaffAccessEventTable)

    var requestId by StaffAccessEventTable.requestId
    var at by StaffAccessEventTable.at
    var method by StaffAccessEventTable.method
    var path by StaffAccessEventTable.path
    var operation by StaffAccessEventTable.operation

    /** The ops function called, its input as JSON, and how many rows it answered. */
    var functionName by StaffAccessEventTable.functionName
    var functionInput by StaffAccessEventTable.functionInput
    var rowCount by StaffAccessEventTable.rowCount
    var permissions by StaffAccessEventTable.permissions
    var organizationId by StaffAccessEventTable.organizationId
    var projectId by StaffAccessEventTable.projectId
    var status by StaffAccessEventTable.status
    var errorCode by StaffAccessEventTable.errorCode
    var durationMs by StaffAccessEventTable.durationMs
    var ipAddress by StaffAccessEventTable.ipAddress
    var userAgent by StaffAccessEventTable.userAgent
}
