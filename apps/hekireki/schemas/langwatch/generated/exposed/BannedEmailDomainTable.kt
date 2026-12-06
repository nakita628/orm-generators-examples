package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * A sign-up email domain a platform operator banned (ADR-218): it and every subdomain are refused
 * at sign-up as a throwaway address. Platform-wide; owned by the organization module.
 */
object BannedEmailDomainTable : IdTable<String>("\"BannedEmailDomain\"") {
    override val id = text("id").entityId()

    /** Lowercase, no leading `@` or dot, at least two labels. */
    val domain = text("domain").uniqueIndex("\"BannedEmailDomain_domain_key\"")
    val reason = text("reason").nullable()

    /** The operator who banned it, or who approved the agent that did. */
    val bannedById = text("bannedById")

    /** `ops` (the Ops screen) or `agent` (an approved staff access session). */
    val via = text("via").default("ops")

    /** The staff access request an agent's ban ran under. */
    val staffAccessRequestId = text("staffAccessRequestId").nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"BannedEmailDomain_pkey\"")

    init {
        index("\"BannedEmailDomain_createdAt_idx\"", false, createdAt)
    }
}
