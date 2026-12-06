package shelf.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

object ProblemReportTable : IdTable<String>("\"ProblemReport\"") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val content = text("content")
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updatedAt", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val assetId =
        reference(
            "assetId",
            AssetTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"ProblemReport_assetId_fkey\"",
        )
    val organizationId =
        reference(
            "organizationId",
            OrganizationTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"ProblemReport_organizationId_fkey\"",
        )
    val reporterId =
        optReference(
            "reporterId",
            UserTable,
            onDelete = ReferenceOption.SET_NULL,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"ProblemReport_reporterId_fkey\"",
        )
    val resolvedAt = pgTimestamp("resolvedAt", 3).nullable()
    val resolvedById =
        optReference(
            "resolvedById",
            UserTable,
            onDelete = ReferenceOption.SET_NULL,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"ProblemReport_resolvedById_fkey\"",
        )
    val noteId =
        reference(
            "noteId",
            NoteTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"ProblemReport_noteId_fkey\"",
        ).uniqueIndex("\"ProblemReport_noteId_key\"")
    override val primaryKey = PrimaryKey(id, name = "\"ProblemReport_pkey\"")

    init {
        index("\"ProblemReport_assetId_idx\"", false, assetId)
        index("\"ProblemReport_organizationId_idx\"", false, organizationId)
        index("\"ProblemReport_reporterId_idx\"", false, reporterId)
        index("\"ProblemReport_resolvedById_idx\"", false, resolvedById)
        index(
            "\"ProblemReport_organizationId_createdAt_id_idx\"",
            false,
            functions =
                listOf(indexExpression("\"organizationId\""), indexExpression("\"createdAt\" DESC"), indexExpression("\"id\" DESC")),
        )
    }
}
