package linkwarden.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

object VerificationTable : IdTable<String>("\"Verification\"") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val identifier = text("identifier")
    val value = text("value")
    val expiresAt = pgTimestamp("expiresAt", 3)
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updatedAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"Verification_pkey\"")

    init {
        index("\"Verification_identifier_idx\"", false, identifier)
    }
}
