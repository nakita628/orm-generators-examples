package openpanel.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.TextColumnType
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import org.jetbrains.exposed.v1.core.java.javaUUID
import java.time.Instant
import java.time.temporal.ChronoUnit
import java.util.UUID

object ProfileDeletionTable : IdTable<UUID>("profile_deletions") {
    override val id = javaUUID("id").databaseDefault("gen_random_uuid()").entityId()
    val projectId =
        reference(
            "projectId",
            ProjectTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"profile_deletions_projectId_fkey\"",
        )
    val profileId = text("profileId").nullable()
    val status =
        pgEnum("status", "\"ProfileDeletionStatus\"", ProfileDeletionStatus.entries, ProfileDeletionStatus::dbName).default(
            ProfileDeletionStatus.PENDING,
        )
    val requestedAt = pgTimestamp("requestedAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val sessionIds = array("sessionIds", TextColumnType()).nullable().databaseDefault("'{}'") { emptyList() }
    val attempts = integer("attempts").default(0)
    val nextAttemptAt = pgTimestamp("nextAttemptAt", 3).nullable()
    val hiddenAt = pgTimestamp("hiddenAt", 3).nullable()
    val completedAt = pgTimestamp("completedAt", 3).nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updatedAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "profile_deletions_pkey")

    init {
        index("\"profile_deletions_projectId_profileId_idx\"", false, projectId, profileId)
        index("\"profile_deletions_status_requestedAt_idx\"", false, status, requestedAt)
    }
}
