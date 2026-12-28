package jitsu.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

object DomainClaimTable : IdTable<String>("\"DomainClaim\"") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val workspaceId = text("workspaceId")
    val domain = text("domain")
    val status = text("status").default("pending")
    val verifiedAt = pgTimestamptz("verifiedAt", 3).nullable()
    val verifiedVia = text("verifiedVia").nullable()
    val verifiedValue = text("verifiedValue").nullable()
    val lastCheckedAt = pgTimestamptz("lastCheckedAt", 3).nullable()
    val lastError = text("lastError").nullable()
    val createdAt = pgTimestamptz("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamptz("updatedAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"DomainClaim_pkey\"")

    init {
        index("\"DomainClaim_domain_idx\"", false, domain)
        uniqueIndex("\"DomainClaim_workspaceId_domain_key\"", workspaceId, domain)
    }
}
