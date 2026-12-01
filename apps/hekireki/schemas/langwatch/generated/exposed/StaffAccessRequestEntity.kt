package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/** One staff access request and, once redeemed, the one-hour session it became. */
class StaffAccessRequestEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, StaffAccessRequestEntity>(StaffAccessRequestTable)

    var requesterId by StaffAccessRequestTable.requesterId
    var ownerUserId by StaffAccessRequestTable.ownerUserId
    var scopes by StaffAccessRequestTable.scopes

    /** The ops functions the approval named; the passkey signed this list. */
    var functions by StaffAccessRequestTable.functions
    var organizationId by StaffAccessRequestTable.organizationId
    var organizationName by StaffAccessRequestTable.organizationName

    /** A copy side's other organization, signed with the approval (staff-access module ADR-002). */
    var counterpartOrganizationId by StaffAccessRequestTable.counterpartOrganizationId
    var counterpartOrganizationName by StaffAccessRequestTable.counterpartOrganizationName

    /** What a copy target may create, fixed when asked; shown, signed and enforced as stored. */
    var copyGrant by StaffAccessRequestTable.copyGrant
    var reason by StaffAccessRequestTable.reason
    var codeChallenge by StaffAccessRequestTable.codeChallenge
    var machine by StaffAccessRequestTable.machine
    var requestIp by StaffAccessRequestTable.requestIp
    var status by StaffAccessRequestTable.status
    var expiresAt by StaffAccessRequestTable.expiresAt
    var approvedAt by StaffAccessRequestTable.approvedAt
    var spendApproved by StaffAccessRequestTable.spendApproved
    var approvalCredentialId by StaffAccessRequestTable.approvalCredentialId
    var approvalSignature by StaffAccessRequestTable.approvalSignature
    var signedHash by StaffAccessRequestTable.signedHash
    var redeemedAt by StaffAccessRequestTable.redeemedAt
    var pinnedIp by StaffAccessRequestTable.pinnedIp
    var apiKeyId by StaffAccessRequestTable.apiKeyId
    var hashedOpsToken by StaffAccessRequestTable.hashedOpsToken
    var opsTokenLookupId by StaffAccessRequestTable.opsTokenLookupId
    var accessExpiresAt by StaffAccessRequestTable.accessExpiresAt
    var revokedAt by StaffAccessRequestTable.revokedAt
    var revokedByUserId by StaffAccessRequestTable.revokedByUserId
    var revokeCause by StaffAccessRequestTable.revokeCause
    var endAuditedAt by StaffAccessRequestTable.endAuditedAt
    var createdAt by StaffAccessRequestTable.createdAt
}
