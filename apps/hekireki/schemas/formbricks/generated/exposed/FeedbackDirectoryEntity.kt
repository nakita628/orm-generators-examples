package formbricks.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/**
 * Represents a feedback directory (Hub tenant) owned by an organization.
 * Directories group feedback data and are assigned to workspaces for access control.
 *
 * @property id - Unique identifier for the directory
 * @property name - Display name of the directory
 * @property isArchived - Soft delete flag
 * @property organization - The parent organization
 * @property workspaces - Workspaces assigned to this directory
 */
class FeedbackDirectoryEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, FeedbackDirectoryEntity>(FeedbackDirectoryTable)

    val taxonomyContextDelivery by TaxonomyContextDeliveryEntity optionalBackReferencedOn TaxonomyContextDeliveryTable.id
    var createdAt by FeedbackDirectoryTable.createdAt
    var updatedAt by FeedbackDirectoryTable.updatedAt
    var name by FeedbackDirectoryTable.name
    var isArchived by FeedbackDirectoryTable.isArchived
    var organizationId by FeedbackDirectoryTable.organizationId

    /** Retained when the dataset loses its last workspace; defaults only on creation. */
    var knowledgeGraphId by FeedbackDirectoryTable.knowledgeGraphId
    var organization by OrganizationEntity referencedOn FeedbackDirectoryTable.organizationId
    val workspaces by FeedbackDirectoryWorkspaceEntity referrersOn FeedbackDirectoryWorkspaceTable.feedbackDirectoryId
    val feedbackSources by FeedbackSourceEntity referrersOn FeedbackSourceTable.feedbackDirectoryId
    val charts by ChartEntity referrersOn ChartTable.feedbackDirectoryId

    /** How the Dashboard Viewer access conditions combine: every one ("all") or at least one ("any"). */
    var viewerAccessJoin by FeedbackDirectoryTable.viewerAccessJoin

    /** Dashboard Viewer access (ENG-7476, ADR-0061): with no conditions, Dashboard Viewers see every record. */
    val viewerAccessConditions by FeedbackDirectoryViewerConditionEntity referrersOn
        FeedbackDirectoryViewerConditionTable.feedbackDirectoryId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(FeedbackDirectoryTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
