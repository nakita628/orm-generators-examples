package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/** The email domains that allow plus-addressed sign-ups (ADR-221); organization owns it. */
object PlusAddressDomainTable : IdTable<String>("\"PlusAddressDomain\"") {
    override val id = text("id").entityId()

    /** Lowercase ASCII, no leading `@` or dot, at least two labels. */
    val domain = text("domain").uniqueIndex("\"PlusAddressDomain_domain_key\"")
    val reason = text("reason").nullable()

    /** The operator who allowed it, or who approved the agent that did; null for the seed. */
    val allowedById = text("allowedById").nullable()

    /** `ops` (the Ops screen), `agent` (an approved staff access session) or `seed` (migration). */
    val via = text("via").default("ops")

    /** The staff access request an agent's change ran under. */
    val staffAccessRequestId = text("staffAccessRequestId").nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"PlusAddressDomain_pkey\"")

    init {
        index("\"PlusAddressDomain_createdAt_idx\"", false, createdAt)
    }
}
