package triggerdev.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * One row per change to a skew protection threshold (the environment's, or one task's): set,
 * moved or cleared. Written in the same transaction as the change. Read by the Deployments
 * History popover.
 */
class SkewProtectionThresholdChangeEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, SkewProtectionThresholdChangeEntity>(SkewProtectionThresholdChangeTable)

    var environment by RuntimeEnvironmentEntity referencedOn SkewProtectionThresholdChangeTable.environmentId
    var environmentId by SkewProtectionThresholdChangeTable.environmentId

    /** The task whose threshold changed. Null for the environment's threshold. */
    var taskIdentifier by SkewProtectionThresholdChangeTable.taskIdentifier

    /** "set" | "cleared" | "cleared-by-rollback" */
    var kind by SkewProtectionThresholdChangeTable.kind

    /** The threshold version the row is about (for a clear, the version that was cleared). */
    var version by SkewProtectionThresholdChangeTable.version

    /** The current deployment's version when the change was made. */
    var currentVersion by SkewProtectionThresholdChangeTable.currentVersion

    /** "dashboard" | "api" | "rollback" | "migrated" */
    var source by SkewProtectionThresholdChangeTable.source1
    var userId by SkewProtectionThresholdChangeTable.userId
    var apiKeyName by SkewProtectionThresholdChangeTable.apiKeyName
    var createdAt by SkewProtectionThresholdChangeTable.createdAt
}
