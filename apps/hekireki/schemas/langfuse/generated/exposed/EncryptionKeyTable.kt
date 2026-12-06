package langfuse.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

object EncryptionKeyTable : IdTable<String>("encryption_keys") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val createdAt = pgTimestamp("created_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updated_at", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val version = integer("version").uniqueIndex("encryption_keys_version_key")
    val wrappedKey = binary("wrapped_key")
    val provider = text("provider")
    val kekRef = text("kek_ref")
    val status =
        pgEnum("status", "\"EncryptionKeyStatus\"", EncryptionKeyStatus.entries, EncryptionKeyStatus::dbName).default(
            EncryptionKeyStatus.ACTIVE,
        )
    override val primaryKey = PrimaryKey(id, name = "encryption_keys_pkey")
}
