package formbricks.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * Records when a survey is shown to a user.
 * Tracks survey display history and response status.
 *
 * @property id - Unique identifier for the display event
 * @property survey - The survey that was displayed
 * @property contact - The contact who saw the survey
 * @property response - The associated response if one exists
 * @property creativeId - The creative that opened the survey. No foreign key, so the record survives the creative's deletion.
 */
object DisplayTable : IdTable<String>("\"Display\"") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updated_at", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val surveyId =
        reference(
            "surveyId",
            SurveyTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"Display_surveyId_fkey\"",
        )
    val contactId =
        optReference(
            "contactId",
            ContactTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"Display_contactId_fkey\"",
        )
    val creativeId = text("creativeId").nullable()
    val distributionId =
        optReference(
            "distributionId",
            DistributionTable,
            onDelete = ReferenceOption.SET_NULL,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"Display_distributionId_fkey\"",
        )

    /**
     * The `source` link parameter of the link that showed the survey, kept only with a distribution: a
     * Social post's network, so its opens split by network like its responses (`meta.source`). Null on
     * opens from before it was kept. Omitted from reads without a `select` (PRISMA_GLOBAL_OMIT).
     */
    val source1 = text("source").nullable()
    override val primaryKey = PrimaryKey(id, name = "\"Display_pkey\"")

    init {
        index("\"Display_surveyId_created_at_idx\"", false, surveyId, createdAt)
        index("\"Display_distributionId_created_at_idx\"", false, distributionId, createdAt)
        index("\"Display_contactId_created_at_idx\"", false, contactId, createdAt)
    }
}
