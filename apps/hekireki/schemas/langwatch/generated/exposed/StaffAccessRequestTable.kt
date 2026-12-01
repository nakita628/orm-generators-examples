package langwatch.models

import org.jetbrains.exposed.v1.core.TextColumnType
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/** One staff access request and, once redeemed, the one-hour session it became. */
object StaffAccessRequestTable : IdTable<String>("\"StaffAccessRequest\"") {
    override val id = text("id").entityId()
    val requesterId = text("requesterId")
    val ownerUserId = text("ownerUserId")
    val scopes = array("scopes", TextColumnType()).nullable()

    /** The ops functions the approval named; the passkey signed this list. */
    val functions = array("functions", TextColumnType()).nullable().databaseDefault("'{}'") { emptyList() }
    val organizationId = text("organizationId").nullable()
    val organizationName = text("organizationName").nullable()

    /** A copy side's other organization, signed with the approval (staff-access module ADR-002). */
    val counterpartOrganizationId = text("counterpartOrganizationId").nullable()
    val counterpartOrganizationName = text("counterpartOrganizationName").nullable()

    /** What a copy target may create, fixed when asked; shown, signed and enforced as stored. */
    val copyGrant = array("copyGrant", TextColumnType()).nullable().databaseDefault("'{}'") { emptyList() }
    val reason = text("reason")
    val codeChallenge = text("codeChallenge")
    val machine = text("machine")
    val requestIp = text("requestIp").nullable()
    val status = text("status")
    val expiresAt = pgTimestamp("expiresAt", 3)
    val approvedAt = pgTimestamp("approvedAt", 3).nullable()
    val spendApproved = bool("spendApproved").default(false)
    val approvalCredentialId = text("approvalCredentialId").nullable()
    val approvalSignature = text("approvalSignature").nullable()
    val signedHash = text("signedHash").nullable()
    val redeemedAt = pgTimestamp("redeemedAt", 3).nullable()
    val pinnedIp = text("pinnedIp").nullable()
    val apiKeyId = text("apiKeyId").nullable().uniqueIndex("\"StaffAccessRequest_apiKeyId_key\"")
    val hashedOpsToken = text("hashedOpsToken").nullable()
    val opsTokenLookupId = text("opsTokenLookupId").nullable().uniqueIndex("\"StaffAccessRequest_opsTokenLookupId_key\"")
    val accessExpiresAt = pgTimestamp("accessExpiresAt", 3).nullable()
    val revokedAt = pgTimestamp("revokedAt", 3).nullable()
    val revokedByUserId = text("revokedByUserId").nullable()
    val revokeCause = text("revokeCause").nullable()
    val endAuditedAt = pgTimestamp("endAuditedAt", 3).nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"StaffAccessRequest_pkey\"")

    init {
        index("\"StaffAccessRequest_requesterId_createdAt_idx\"", false, requesterId, createdAt)
        index("\"StaffAccessRequest_status_accessExpiresAt_idx\"", false, status, accessExpiresAt)
        index("\"StaffAccessRequest_createdAt_idx\"", false, createdAt)
    }
}
