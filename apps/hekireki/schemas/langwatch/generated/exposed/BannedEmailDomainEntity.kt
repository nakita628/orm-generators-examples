package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/**
 * A sign-up email domain a platform operator banned (ADR-218): it and every subdomain are refused
 * at sign-up as a throwaway address. Platform-wide; owned by the organization module.
 */
class BannedEmailDomainEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, BannedEmailDomainEntity>(BannedEmailDomainTable)

    /** Lowercase, no leading `@` or dot, at least two labels. */
    var domain by BannedEmailDomainTable.domain
    var reason by BannedEmailDomainTable.reason

    /** The operator who banned it, or who approved the agent that did. */
    var bannedById by BannedEmailDomainTable.bannedById

    /** `ops` (the Ops screen) or `agent` (an approved staff access session). */
    var via by BannedEmailDomainTable.via

    /** The staff access request an agent's ban ran under. */
    var staffAccessRequestId by BannedEmailDomainTable.staffAccessRequestId
    var createdAt by BannedEmailDomainTable.createdAt
}
