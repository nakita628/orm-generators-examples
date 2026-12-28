package formbricks.models

import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/** Durable delivery metadata, owned by the dataset. Failure never pauses classification. */
object TaxonomyContextDeliveryTable : IdTable<String>("\"TaxonomyContextDelivery\"") {
    override val id =
        text("feedbackDirectoryId")
            .references(
                FeedbackDirectoryTable.id,
                onDelete = ReferenceOption.CASCADE,
                onUpdate = ReferenceOption.CASCADE,
                fkName = "\"TaxonomyContextDelivery_feedbackDirectoryId_fkey\"",
            ).entityId()
    val desiredVersion = integer("desiredVersion").default(1)
    val desiredGraphId = text("desiredGraphId")
    val desiredGraphRevision = integer("desiredGraphRevision")
    val appliedVersion = integer("appliedVersion").default(0)
    val appliedGraphId = text("appliedGraphId").nullable()
    val appliedGraphRevision = integer("appliedGraphRevision").nullable()
    val appliedContentHash = text("appliedContentHash").nullable()
    val attempts = integer("attempts").default(0)
    val nextAttemptAt =
        pgTimestamp("nextAttemptAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val leaseToken = text("leaseToken").nullable()
    val leaseExpiresAt = pgTimestamp("leaseExpiresAt", 3).nullable()
    val correlationId = text("correlationId").databaseDefault("(gen_random_uuid())::text")
    val lastFailureCategory = text("lastFailureCategory").nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updatedAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"TaxonomyContextDelivery_pkey\"")
}
