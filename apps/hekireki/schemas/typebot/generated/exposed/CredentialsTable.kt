package typebot.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

object CredentialsTable : IdTable<String>("\"Credentials\"") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val refreshReservationId = text("refreshReservationId").nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val workspaceId =
        reference(
            "workspaceId",
            WorkspaceTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"Credentials_workspaceId_fkey\"",
        )
    val data = text("data")
    val name = text("name")
    val type = text("type")
    val iv = text("iv")
    override val primaryKey = PrimaryKey(id, name = "\"Credentials_pkey\"")
}
