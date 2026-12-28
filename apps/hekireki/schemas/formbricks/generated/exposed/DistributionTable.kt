package formbricks.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import org.jetbrains.exposed.v1.json.jsonb
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * One way a link survey is shared, with its own link (`/s/{id}`, ADR 0114), settings and numbers.
 *
 * Every link survey has exactly one Survey link (`isSurveyLink`), which keeps the address `/s/{surveyId}`
 * and can't be archived or deleted. The `distribution_survey_link` trigger on "Survey" creates it when a
 * link survey is inserted or switched to link, and copies the survey's link settings onto it whenever they
 * change, so every writer (the app, seeds, the previous release's pods) keeps it in step. At most one per
 * survey is enforced by the partial unique index "Distribution_surveyId_survey_link_key" (migration only:
 * `@@unique` has no `where`).
 *
 * @property access - "Only people with an invite" replaces the survey's `singleUse.enabled`
 * @property pin - stored as the survey's was: four digits, plain text, never sent to the browser
 * @property slug - the pretty URL, unique instance-wide
 * @property config - type-specific settings
 */
object DistributionTable : IdTable<String>("\"Distribution\"") {
    override val id = text("id").clientDefault { CUID.randomCUID2().toString() }.entityId()
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updated_at", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val name = text("name")
    val type = pgEnum("type", "\"DistributionType\"", DistributionType.entries, DistributionType::dbName)
    val status =
        pgEnum("status", "\"DistributionStatus\"", DistributionStatus.entries, DistributionStatus::dbName).default(DistributionStatus.DRAFT)
    val isSurveyLink = bool("isSurveyLink").default(false)
    val surveyId = text("surveyId")
    val workspaceId =
        reference(
            "workspaceId",
            WorkspaceTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"Distribution_workspaceId_fkey\"",
        )
    val access =
        pgEnum("access", "\"DistributionAccess\"", DistributionAccess.entries, DistributionAccess::dbName).default(
            DistributionAccess.ANYONE,
        )
    val pin = text("pin").nullable()
    val isVerifyEmailEnabled = bool("isVerifyEmailEnabled").default(false)

    /** [SurveyRecaptcha] */
    val recaptcha = jsonb<String>("recaptcha", { it }, { it }).nullable().default("{\"enabled\": false, \"threshold\":0.1}")

    /** [SurveyLinkMetadata] */
    val metadata = jsonb<String>("metadata", { it }, { it }).default("{}")
    val slug = text("slug").nullable().uniqueIndex("\"Distribution_slug_key\"")
    val config = jsonb<String>("config", { it }, { it }).default("{}")
    override val primaryKey = PrimaryKey(id, name = "\"Distribution_pkey\"")

    init {
        index("\"Distribution_surveyId_created_at_idx\"", false, surveyId, createdAt)
        index("\"Distribution_workspaceId_idx\"", false, workspaceId)
        foreignKey(
            surveyId to SurveyTable.id,
            workspaceId to SurveyTable.workspaceId,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            name = "\"Distribution_surveyId_workspaceId_fkey\"",
        )
    }
}
