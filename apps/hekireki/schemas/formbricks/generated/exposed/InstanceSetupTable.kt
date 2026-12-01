package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * Singleton row recording that the instance's initial setup has happened (ENG-7313).
 *
 * "Fresh instance" used to be derived from `user.count() === 0`, which re-arms the unauthenticated
 * administrator sign-up whenever the last user deletes their account. Once this row exists the
 * instance is never fresh again, whatever the user count. The fixed `id` is what keeps it a
 * singleton: a second insert collides on the primary key.
 */
object InstanceSetupTable : IdTable<String>("\"InstanceSetup\"") {
    override val id = text("id").default("instance").entityId()
    val completedAt = pgTimestamp("completedAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"InstanceSetup_pkey\"")
}
