package triggerdev.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * One row per change to a skew protection threshold (the environment's, or one task's): set,
 * moved or cleared. Written in the same transaction as the change. Read by the Deployments
 * History popover.
 */
object SkewProtectionThresholdChangeTable : IdTable<String>("\"SkewProtectionThresholdChange\"") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val environmentId =
        reference(
            "environmentId",
            RuntimeEnvironmentTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"SkewProtectionThresholdChange_environmentId_fkey\"",
        )

    /** The task whose threshold changed. Null for the environment's threshold. */
    val taskIdentifier = text("taskIdentifier").nullable()

    /** "set" | "cleared" | "cleared-by-rollback" */
    val kind = text("kind")

    /** The threshold version the row is about (for a clear, the version that was cleared). */
    val version = text("version")

    /** The current deployment's version when the change was made. */
    val currentVersion = text("currentVersion").nullable()

    /** "dashboard" | "api" | "rollback" | "migrated" */
    val source1 = text("source")
    val userId = text("userId").nullable()
    val apiKeyName = text("apiKeyName").nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"SkewProtectionThresholdChange_pkey\"")

    init {
        index(
            "\"SkewProtectionThresholdChange_environmentId_createdAt_idx\"",
            false,
            functions = listOf(indexExpression("\"environmentId\""), indexExpression("\"createdAt\" DESC")),
        )
    }
}
