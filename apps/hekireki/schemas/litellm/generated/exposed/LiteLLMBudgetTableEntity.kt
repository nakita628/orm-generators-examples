package litellm.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

class LiteLLMBudgetTableEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, LiteLLMBudgetTableEntity>(LiteLLMBudgetTableTable)

    val scopes by LiteLLMBudgetScopeEntity referrersOn LiteLLMBudgetScopeTable.budgetId
    var rolloverMaxBudget by LiteLLMBudgetTableTable.rolloverMaxBudget
    val apps by LiteLLMAppTableEntity optionalReferrersOn LiteLLMAppTableTable.budgetId
    val appGroups by LiteLLMAppGroupTableEntity optionalReferrersOn LiteLLMAppGroupTableTable.budgetId
    val appGroupOrgBudgets by LiteLLMAppGroupCustomerOrgTableEntity optionalReferrersOn LiteLLMAppGroupCustomerOrgTableTable.budgetId
    val appDefaultTiers by LiteLLMAppTableEntity optionalReferrersOn LiteLLMAppTableTable.defaultTierBudgetId
    val appDefaultMembers by LiteLLMAppTableEntity optionalReferrersOn LiteLLMAppTableTable.defaultCustomerMemberBudgetId
    val appOrgTiers by LiteLLMAppCustomerOrgTableEntity optionalReferrersOn LiteLLMAppCustomerOrgTableTable.tierBudgetId
    val appOrgBudgets by LiteLLMAppCustomerOrgTableEntity optionalReferrersOn LiteLLMAppCustomerOrgTableTable.budgetId
    val appMemberBudgets by LiteLLMAppCustomerMemberTableEntity optionalReferrersOn LiteLLMAppCustomerMemberTableTable.budgetId
    val appOrgOverrides by LiteLLMAppCustomerOrgTableEntity optionalReferrersOn LiteLLMAppCustomerOrgTableTable.budgetOverrideId
    val appOrgMembers by LiteLLMAppCustomerOrgTableEntity optionalReferrersOn LiteLLMAppCustomerOrgTableTable.customerMemberBudgetId
    val appMemberOverrides by LiteLLMAppCustomerMemberTableEntity optionalReferrersOn LiteLLMAppCustomerMemberTableTable.budgetOverrideId
    val customerOrganizationDefaults by LiteLLMCustomerOrganizationTableEntity optionalReferrersOn
        LiteLLMCustomerOrganizationTableTable.defaultBudgetTemplateId
    val customerOrganizations by LiteLLMCustomerOrganizationTableEntity optionalReferrersOn LiteLLMCustomerOrganizationTableTable.budgetId
    val customerTeams by LiteLLMCustomerTeamTableEntity optionalReferrersOn LiteLLMCustomerTeamTableTable.budgetId
    val customerMembers by LiteLLMCustomerMemberTableEntity optionalReferrersOn LiteLLMCustomerMemberTableTable.budgetId
    val customerMemberOverrides by LiteLLMCustomerMemberTableEntity optionalReferrersOn LiteLLMCustomerMemberTableTable.budgetOverrideId
    val customerTeamOverrides by LiteLLMCustomerTeamTableEntity optionalReferrersOn LiteLLMCustomerTeamTableTable.budgetOverrideId
    var name by LiteLLMBudgetTableTable.name
    var maxBudget by LiteLLMBudgetTableTable.maxBudget
    var softBudget by LiteLLMBudgetTableTable.softBudget
    var maxParallelRequests by LiteLLMBudgetTableTable.maxParallelRequests
    var tpmLimit by LiteLLMBudgetTableTable.tpmLimit
    var rpmLimit by LiteLLMBudgetTableTable.rpmLimit
    var tpdLimit by LiteLLMBudgetTableTable.tpdLimit
    var modelMaxBudget by LiteLLMBudgetTableTable.modelMaxBudget
    var modelTpmLimit by LiteLLMBudgetTableTable.modelTpmLimit
    var modelRpmLimit by LiteLLMBudgetTableTable.modelRpmLimit
    var budgetDuration by LiteLLMBudgetTableTable.budgetDuration
    var budgetLimits by LiteLLMBudgetTableTable.budgetLimits
    var capPolicy by LiteLLMBudgetTableTable.capPolicy
    var budgetResetAt by LiteLLMBudgetTableTable.budgetResetAt
    var budgetResetCount by LiteLLMBudgetTableTable.budgetResetCount
    var allowedModels by LiteLLMBudgetTableTable.allowedModels
    var tempBudgetIncrease by LiteLLMBudgetTableTable.tempBudgetIncrease
    var tempBudgetExpiry by LiteLLMBudgetTableTable.tempBudgetExpiry
    var createdAt by LiteLLMBudgetTableTable.createdAt
    var createdBy by LiteLLMBudgetTableTable.createdBy
    var updatedAt by LiteLLMBudgetTableTable.updatedAt
    var updatedBy by LiteLLMBudgetTableTable.updatedBy
    val organization by LiteLLMOrganizationTableEntity referrersOn LiteLLMOrganizationTableTable.budgetId
    val projects by LiteLLMProjectTableEntity optionalReferrersOn LiteLLMProjectTableTable.budgetId
    val keys by LiteLLMVerificationTokenEntity optionalReferrersOn LiteLLMVerificationTokenTable.budgetId
    val endUsers by LiteLLMEndUserTableEntity optionalReferrersOn LiteLLMEndUserTableTable.budgetId
    val tags by LiteLLMTagTableEntity optionalReferrersOn LiteLLMTagTableTable.budgetId
    val modelAccessGroups by LiteLLMModelAccessGroupBudgetTableEntity optionalReferrersOn LiteLLMModelAccessGroupBudgetTableTable.budgetId
    val teamMembership by LiteLLMTeamMembershipEntity optionalReferrersOn LiteLLMTeamMembershipTable.budgetId
    val organizationMembership by LiteLLMOrganizationMembershipEntity optionalReferrersOn LiteLLMOrganizationMembershipTable.budgetId

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(LiteLLMBudgetTableTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
