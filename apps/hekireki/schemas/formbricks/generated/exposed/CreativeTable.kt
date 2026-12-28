package formbricks.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import org.jetbrains.exposed.v1.json.jsonb
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * A feedback button, a banner or a Pop-up. Opens at most one Destination: a survey (`surveyId`), a link
 * (`linkUrl`) or, for a feedback button or a banner, a Pop-up (`popupId`), never more than one.
 *
 * @property type - Fixed at creation.
 * @property content - Per-type JSON (`FeedbackButtonContent` / `BannerContent` / `PopupContent` in the v3 spec), texts keyed by locale code.
 * @property styling - Per-type JSON (`FeedbackButtonStyling` / `BannerStyling` / `PopupStyling` in the v3 spec). A Pop-up's kit is `brandKitId`, not part of the JSON.
 * @property survey - The Destination survey, in the same workspace by construction of the composite key. For a Pop-up: the survey its Survey item holds, or the one its Button opens.
 * @property brandKit - The brand kit a Pop-up wears (ADR 0109); `null` for the other types.
 * @property popup - The Pop-up a feedback button or a banner opens, in the same workspace by construction of the composite key.
 * @property delaySeconds - A Pop-up's delay before it shows; `null` or 0 is none. Pop-ups only.
 * @property showConditions - Show when (`ZShowConditions`, shared with surveys); null always shows.
 * @property autoSelectLanguage - The browser's language picks the texts' language when the site sets none; null (never chosen, as on Survey) is off.
 */
object CreativeTable : IdTable<String>("\"Creative\"") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updated_at", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val name = text("name")
    val type = pgEnum("type", "\"CreativeType\"", CreativeType.entries, CreativeType::dbName)
    val status = pgEnum("status", "\"CreativeStatus\"", CreativeStatus.entries, CreativeStatus::dbName).default(CreativeStatus.DRAFT)
    val publishedAt = pgTimestamp("publishedAt", 3).nullable()
    val archivedAt = pgTimestamp("archivedAt", 3).nullable()
    val workspaceId =
        reference(
            "workspaceId",
            WorkspaceTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"Creative_workspaceId_fkey\"",
        )
    val createdBy =
        optReference(
            "createdBy",
            UserTable,
            onDelete = ReferenceOption.SET_NULL,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"Creative_createdBy_fkey\"",
        )
    val content = jsonb<String>("content", { it }, { it })
    val styling = jsonb<String>("styling", { it }, { it })
    val surveyId = text("surveyId").nullable()
    val linkUrl = text("linkUrl").nullable()
    val brandKitId =
        optReference(
            "brandKitId",
            BrandKitTable,
            onDelete = ReferenceOption.NO_ACTION,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"Creative_brandKitId_fkey\"",
        )
    val popupId = text("popupId").nullable()
    val delaySeconds = integer("delaySeconds").nullable()
    val showOn = pgEnum("showOn", "\"CreativeShowOn\"", CreativeShowOn.entries, CreativeShowOn::dbName).default(CreativeShowOn.PAGE_VIEW)
    val showConditions = jsonb<String>("showConditions", { it }, { it }).nullable()
    val displayPercentage = double("displayPercentage").nullable()
    val startAt = pgTimestamp("startAt", 3).nullable()
    val endAt = pgTimestamp("endAt", 3).nullable()
    val autoSelectLanguage = bool("autoSelectLanguage").nullable()
    override val primaryKey = PrimaryKey(id, name = "\"Creative_pkey\"")

    init {
        index("\"Creative_workspaceId_updated_at_idx\"", false, workspaceId, updatedAt)
        index("\"Creative_workspaceId_created_at_idx\"", false, workspaceId, createdAt)
        index("\"Creative_workspaceId_name_idx\"", false, workspaceId, name)
        index("\"Creative_surveyId_idx\"", false, surveyId)
        index("\"Creative_brandKitId_idx\"", false, brandKitId)
        index("\"Creative_popupId_idx\"", false, popupId)
        uniqueIndex("\"Creative_id_workspaceId_key\"", id, workspaceId)
        foreignKey(
            surveyId to SurveyTable.id,
            workspaceId to SurveyTable.workspaceId,
            onDelete = ReferenceOption.NO_ACTION,
            onUpdate = ReferenceOption.NO_ACTION,
            name = "\"Creative_surveyId_workspaceId_fkey\"",
        )
        foreignKey(
            popupId to CreativeTable.id,
            workspaceId to CreativeTable.workspaceId,
            onDelete = ReferenceOption.NO_ACTION,
            onUpdate = ReferenceOption.NO_ACTION,
            name = "\"Creative_popupId_workspaceId_fkey\"",
        )
    }
}
