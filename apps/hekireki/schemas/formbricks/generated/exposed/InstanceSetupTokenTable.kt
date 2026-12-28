package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * Singleton row holding the generated setup token of an instance that has not been set up yet (ENG-7531).
 *
 * The first replica to boot inserts it and the others read it, so all of them print and accept the same
 * token. Encrypted with `ENCRYPTION_KEY`. Deleted in the transaction that writes {@link InstanceSetup};
 * it can't be a column there, because the existence of that row means setup is done. Unused when the
 * operator sets `SETUP_TOKEN`.
 */
object InstanceSetupTokenTable : IdTable<String>("\"InstanceSetupToken\"") {
    override val id = text("id").default("instance").entityId()
    val encryptedToken = text("encryptedToken")
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"InstanceSetupToken_pkey\"")
}
