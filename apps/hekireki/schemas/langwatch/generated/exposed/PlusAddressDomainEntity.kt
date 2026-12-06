package langwatch.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityClass

/** The email domains that allow plus-addressed sign-ups (ADR-221); organization owns it. */
class PlusAddressDomainEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, PlusAddressDomainEntity>(PlusAddressDomainTable)

    /** Lowercase ASCII, no leading `@` or dot, at least two labels. */
    var domain by PlusAddressDomainTable.domain
    var reason by PlusAddressDomainTable.reason

    /** The operator who allowed it, or who approved the agent that did; null for the seed. */
    var allowedById by PlusAddressDomainTable.allowedById

    /** `ops` (the Ops screen), `agent` (an approved staff access session) or `seed` (migration). */
    var via by PlusAddressDomainTable.via

    /** The staff access request an agent's change ran under. */
    var staffAccessRequestId by PlusAddressDomainTable.staffAccessRequestId
    var createdAt by PlusAddressDomainTable.createdAt
}
