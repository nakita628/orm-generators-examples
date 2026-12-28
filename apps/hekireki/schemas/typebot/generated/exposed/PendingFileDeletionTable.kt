package typebot.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import org.jetbrains.exposed.v1.json.jsonb
import java.time.Instant
import java.time.temporal.ChronoUnit

object PendingFileDeletionTable : IdTable<String>("\"PendingFileDeletion\"") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val workspaceId = text("workspaceId")
    val typebotId = text("typebotId")
    val resultIds = jsonb<String>("resultIds", { it }, { it })
    val deleteBot = bool("deleteBot")
    val exportVersion = text("exportVersion").nullable()
    val stores = jsonb<String>("stores", { it }, { it })
    val recheck = bool("recheck").default(false)
    val nextAttemptAt =
        pgTimestamp("nextAttemptAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"PendingFileDeletion_pkey\"")

    init {
        index("\"PendingFileDeletion_nextAttemptAt_idx\"", false, nextAttemptAt)
        index("\"PendingFileDeletion_typebotId_idx\"", false, typebotId)
    }
}
