package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * A Member attribute key (ENG-7468): one entry of an organization-wide list that Owners and Managers
 * define, such as Country. Dashboard Viewer access matches a Feedback Record field against a viewer's
 * values for a key. The built-in Email attribute is never stored: it is read from the login email.
 *
 * @property key - The identifier used in Dashboard Viewer access and CSV columns. Never changes.
 * @property label - The name shown as a column and field label
 */
class MemberAttributeKeyEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, MemberAttributeKeyEntity>(MemberAttributeKeyTable)

    var createdAt by MemberAttributeKeyTable.createdAt
    var updatedAt by MemberAttributeKeyTable.updatedAt
    var organization by OrganizationEntity referencedOn MemberAttributeKeyTable.organizationId
    var organizationId by MemberAttributeKeyTable.organizationId
    var key by MemberAttributeKeyTable.key
    var label by MemberAttributeKeyTable.label
    var description by MemberAttributeKeyTable.description
    val values by MemberAttributeValueEntity referrersOn MemberAttributeValueTable.attributeKeyId
    val inviteValues by InviteAttributeValueEntity referrersOn InviteAttributeValueTable.attributeKeyId
    val dashboardViewerAccess by FeedbackDirectoryViewerConditionEntity optionalReferrersOn
        FeedbackDirectoryViewerConditionTable.attributeKeyId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(MemberAttributeKeyTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
