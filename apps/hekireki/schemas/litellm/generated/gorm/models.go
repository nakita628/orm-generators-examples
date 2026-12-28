package model

import (
	"database/sql/driver"
	"fmt"
	"strconv"
	"strings"
	"time"

	"github.com/google/uuid"
	"github.com/lucsky/cuid"
	"gorm.io/datatypes"
	"gorm.io/gorm"
)

type LiteLLMBudgetTable struct {
	RolloverMaxBudget            *float64                             `gorm:"column:rollover_max_budget;type:double precision" json:"rollover_max_budget"`
	BudgetID                     string                               `gorm:"column:budget_id;primaryKey" json:"budget_id"`
	Name                         *string                              `gorm:"column:name" json:"name"`
	MaxBudget                    *float64                             `gorm:"column:max_budget;type:double precision" json:"max_budget"`
	SoftBudget                   *float64                             `gorm:"column:soft_budget;type:double precision" json:"soft_budget"`
	MaxParallelRequests          *int                                 `gorm:"column:max_parallel_requests;size:32" json:"max_parallel_requests"`
	TpmLimit                     *int64                               `gorm:"column:tpm_limit" json:"tpm_limit"`
	RpmLimit                     *int64                               `gorm:"column:rpm_limit" json:"rpm_limit"`
	TpdLimit                     *int64                               `gorm:"column:tpd_limit" json:"tpd_limit"`
	ModelMaxBudget               datatypes.JSON                       `gorm:"column:model_max_budget" json:"model_max_budget"`
	ModelTpmLimit                datatypes.JSON                       `gorm:"column:model_tpm_limit" json:"model_tpm_limit"`
	ModelRpmLimit                datatypes.JSON                       `gorm:"column:model_rpm_limit" json:"model_rpm_limit"`
	BudgetDuration               *string                              `gorm:"column:budget_duration" json:"budget_duration"`
	BudgetLimits                 datatypes.JSON                       `gorm:"column:budget_limits" json:"budget_limits"`
	CapPolicy                    *string                              `gorm:"column:cap_policy" json:"cap_policy"`
	BudgetResetAt                *DateTime                            `gorm:"column:budget_reset_at;type:timestamp(3)" json:"budget_reset_at"`
	BudgetResetCount             int                                  `gorm:"column:budget_reset_count;size:32;default:0;not null" json:"budget_reset_count"`
	AllowedModels                ScalarList[string]                   `gorm:"column:allowed_models;type:text[]" json:"allowed_models"`
	TempBudgetIncrease           *float64                             `gorm:"column:temp_budget_increase;type:double precision" json:"temp_budget_increase"`
	TempBudgetExpiry             *DateTime                            `gorm:"column:temp_budget_expiry;type:timestamp(3)" json:"temp_budget_expiry"`
	CreatedAt                    DateTime                             `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy                    string                               `gorm:"column:created_by;not null" json:"created_by"`
	UpdatedAt                    DateTime                             `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy                    string                               `gorm:"column:updated_by;not null" json:"updated_by"`
	Apps                         []LiteLLMAppTable                    `gorm:"foreignKey:BudgetID;references:BudgetID;constraint:LiteLLM_AppTable_budget_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	AppGroups                    []LiteLLMAppGroupTable               `gorm:"foreignKey:BudgetID;references:BudgetID;constraint:LiteLLM_AppGroupTable_budget_id_fkey,OnUpdate:CASCADE,OnDelete:RESTRICT"`
	AppGroupOrgBudgets           []LiteLLMAppGroupCustomerOrgTable    `gorm:"foreignKey:BudgetID;references:BudgetID;constraint:LiteLLM_AppGroupCustomerOrgTable_budget_id_fkey,OnUpdate:CASCADE,OnDelete:RESTRICT"`
	AppDefaultTiers              []LiteLLMAppTable                    `gorm:"foreignKey:DefaultTierBudgetID;references:BudgetID;constraint:LiteLLM_AppTable_default_tier_budget_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	AppDefaultMembers            []LiteLLMAppTable                    `gorm:"foreignKey:DefaultCustomerMemberBudgetID;references:BudgetID;constraint:LiteLLM_AppTable_default_customer_member_budget_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	AppOrgTiers                  []LiteLLMAppCustomerOrgTable         `gorm:"foreignKey:TierBudgetID;references:BudgetID;constraint:LiteLLM_AppCustomerOrgTable_tier_budget_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	AppOrgBudgets                []LiteLLMAppCustomerOrgTable         `gorm:"foreignKey:BudgetID;references:BudgetID;constraint:LiteLLM_AppCustomerOrgTable_budget_id_fkey,OnUpdate:CASCADE,OnDelete:RESTRICT"`
	AppMemberBudgets             []LiteLLMAppCustomerMemberTable      `gorm:"foreignKey:BudgetID;references:BudgetID;constraint:LiteLLM_AppCustomerMemberTable_budget_id_fkey,OnUpdate:CASCADE,OnDelete:RESTRICT"`
	AppOrgOverrides              []LiteLLMAppCustomerOrgTable         `gorm:"foreignKey:BudgetOverrideID;references:BudgetID;constraint:LiteLLM_AppCustomerOrgTable_budget_override_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	AppOrgMembers                []LiteLLMAppCustomerOrgTable         `gorm:"foreignKey:CustomerMemberBudgetID;references:BudgetID;constraint:LiteLLM_AppCustomerOrgTable_customer_member_budget_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	AppMemberOverrides           []LiteLLMAppCustomerMemberTable      `gorm:"foreignKey:BudgetOverrideID;references:BudgetID;constraint:LiteLLM_AppCustomerMemberTable_budget_override_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	CustomerOrganizationDefaults []LiteLLMCustomerOrganizationTable   `gorm:"foreignKey:DefaultBudgetTemplateID;references:BudgetID;constraint:LiteLLM_CustomerOrganizationTable_default_budget_template__fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	CustomerOrganizations        []LiteLLMCustomerOrganizationTable   `gorm:"foreignKey:BudgetID;references:BudgetID;constraint:LiteLLM_CustomerOrganizationTable_budget_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	CustomerTeams                []LiteLLMCustomerTeamTable           `gorm:"foreignKey:BudgetID;references:BudgetID;constraint:LiteLLM_CustomerTeamTable_budget_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	CustomerMembers              []LiteLLMCustomerMemberTable         `gorm:"foreignKey:BudgetID;references:BudgetID;constraint:LiteLLM_CustomerMemberTable_budget_id_fkey,OnUpdate:CASCADE,OnDelete:RESTRICT"`
	CustomerMemberOverrides      []LiteLLMCustomerMemberTable         `gorm:"foreignKey:BudgetOverrideID;references:BudgetID;constraint:LiteLLM_CustomerMemberTable_budget_override_id_fkey,OnUpdate:CASCADE,OnDelete:RESTRICT"`
	CustomerTeamOverrides        []LiteLLMCustomerTeamTable           `gorm:"foreignKey:BudgetOverrideID;references:BudgetID;constraint:LiteLLM_CustomerTeamTable_budget_override_id_fkey,OnUpdate:CASCADE,OnDelete:RESTRICT"`
	Organization                 []LiteLLMOrganizationTable           `gorm:"foreignKey:BudgetID;references:BudgetID;constraint:LiteLLM_OrganizationTable_budget_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	Projects                     []LiteLLMProjectTable                `gorm:"foreignKey:BudgetID;references:BudgetID;constraint:LiteLLM_ProjectTable_budget_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	Keys                         []LiteLLMVerificationToken           `gorm:"foreignKey:BudgetID;references:BudgetID;constraint:LiteLLM_VerificationToken_budget_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	EndUsers                     []LiteLLMEndUserTable                `gorm:"foreignKey:BudgetID;references:BudgetID;constraint:LiteLLM_EndUserTable_budget_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	Tags                         []LiteLLMTagTable                    `gorm:"foreignKey:BudgetID;references:BudgetID;constraint:LiteLLM_TagTable_budget_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	ModelAccessGroups            []LiteLLMModelAccessGroupBudgetTable `gorm:"foreignKey:BudgetID;references:BudgetID;constraint:LiteLLM_ModelAccessGroupBudgetTable_budget_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	TeamMembership               []LiteLLMTeamMembership              `gorm:"foreignKey:BudgetID;references:BudgetID;constraint:LiteLLM_TeamMembership_budget_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	OrganizationMembership       []LiteLLMOrganizationMembership      `gorm:"foreignKey:BudgetID;references:BudgetID;constraint:LiteLLM_OrganizationMembership_budget_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
}

func (LiteLLMBudgetTable) TableName() string {
	return "LiteLLM_BudgetTable"
}

func (m *LiteLLMBudgetTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.BudgetID == "" {
		m.BudgetID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMBudgetTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMAppGroupTable struct {
	AppGroupID            string                            `gorm:"column:app_group_id;primaryKey" json:"app_group_id"`
	Name                  string                            `gorm:"column:name;uniqueIndex:LiteLLM_AppGroupTable_name_key;not null" json:"name"`
	Description           *string                           `gorm:"column:description" json:"description"`
	Metadata              datatypes.JSON                    `gorm:"column:metadata" json:"metadata"`
	BudgetID              *string                           `gorm:"column:budget_id" json:"budget_id"`
	Spend                 float64                           `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	SpendResetWindow      *string                           `gorm:"column:spend_reset_window" json:"spend_reset_window"`
	CreatedAt             DateTime                          `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy             string                            `gorm:"column:created_by;not null" json:"created_by"`
	UpdatedAt             DateTime                          `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy             string                            `gorm:"column:updated_by;not null" json:"updated_by"`
	Budget                *LiteLLMBudgetTable               `gorm:"foreignKey:BudgetID;references:BudgetID;belongsTo"`
	Apps                  []LiteLLMAppTable                 `gorm:"foreignKey:AppGroupID;references:AppGroupID;constraint:LiteLLM_AppTable_app_group_id_fkey,OnUpdate:CASCADE,OnDelete:RESTRICT"`
	CustomerOrganizations []LiteLLMAppGroupCustomerOrgTable `gorm:"foreignKey:AppGroupID;references:AppGroupID;constraint:LiteLLM_AppGroupCustomerOrgTable_app_group_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
}

func (LiteLLMAppGroupTable) TableName() string {
	return "LiteLLM_AppGroupTable"
}

func (m *LiteLLMAppGroupTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.AppGroupID == "" {
		m.AppGroupID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMAppGroupTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMAppGroupCustomerOrgTable struct {
	AppGroupID       string                            `gorm:"column:app_group_id;primaryKey" json:"app_group_id"`
	CustomerOrgID    string                            `gorm:"column:customer_org_id;primaryKey;index:LiteLLM_AppGroupCustomerOrgTable_customer_org_id_idx" json:"customer_org_id"`
	BudgetID         *string                           `gorm:"column:budget_id" json:"budget_id"`
	Spend            float64                           `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	SpendResetWindow *string                           `gorm:"column:spend_reset_window" json:"spend_reset_window"`
	Budget           *LiteLLMBudgetTable               `gorm:"foreignKey:BudgetID;references:BudgetID;belongsTo"`
	AppGroup         *LiteLLMAppGroupTable             `gorm:"foreignKey:AppGroupID;references:AppGroupID;belongsTo"`
	CustomerOrg      *LiteLLMCustomerOrganizationTable `gorm:"foreignKey:CustomerOrgID;references:CustomerOrgID;belongsTo"`
}

func (LiteLLMAppGroupCustomerOrgTable) TableName() string {
	return "LiteLLM_AppGroupCustomerOrgTable"
}

type LiteLLMAppTable struct {
	AppID                         string                          `gorm:"column:app_id;primaryKey" json:"app_id"`
	AppGroupID                    *string                         `gorm:"column:app_group_id;index:LiteLLM_AppTable_app_group_id_idx" json:"app_group_id"`
	ResourceType                  *string                         `gorm:"column:resource_type;uniqueIndex:LiteLLM_AppTable_resource_type_resource_id_key,priority:1" json:"resource_type"`
	ResourceID                    *string                         `gorm:"column:resource_id;uniqueIndex:LiteLLM_AppTable_resource_type_resource_id_key,priority:2" json:"resource_id"`
	Alias                         string                          `gorm:"column:alias;uniqueIndex:LiteLLM_AppTable_alias_key;not null" json:"alias"`
	Spend                         float64                         `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	SpendResetWindow              *string                         `gorm:"column:spend_reset_window" json:"spend_reset_window"`
	BudgetID                      *string                         `gorm:"column:budget_id" json:"budget_id"`
	DefaultTierBudgetID           *string                         `gorm:"column:default_tier_budget_id" json:"default_tier_budget_id"`
	DefaultCustomerMemberBudgetID *string                         `gorm:"column:default_customer_member_budget_id" json:"default_customer_member_budget_id"`
	AutoCreateCustomers           *bool                           `gorm:"column:auto_create_customers;default:true;not null" json:"auto_create_customers"`
	CustomerMargin                *float64                        `gorm:"column:customer_margin;type:double precision" json:"customer_margin"`
	CreatedAt                     DateTime                        `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy                     string                          `gorm:"column:created_by;not null" json:"created_by"`
	UpdatedAt                     DateTime                        `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy                     string                          `gorm:"column:updated_by;not null" json:"updated_by"`
	AppGroup                      *LiteLLMAppGroupTable           `gorm:"foreignKey:AppGroupID;references:AppGroupID;belongsTo"`
	Budget                        *LiteLLMBudgetTable             `gorm:"foreignKey:BudgetID;references:BudgetID;belongsTo"`
	DefaultTierBudget             *LiteLLMBudgetTable             `gorm:"foreignKey:DefaultTierBudgetID;references:BudgetID;belongsTo"`
	DefaultCustomerMemberBudget   *LiteLLMBudgetTable             `gorm:"foreignKey:DefaultCustomerMemberBudgetID;references:BudgetID;belongsTo"`
	CustomerOrganizations         []LiteLLMAppCustomerOrgTable    `gorm:"foreignKey:AppID;references:AppID;constraint:LiteLLM_AppCustomerOrgTable_app_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	CustomerMembers               []LiteLLMAppCustomerMemberTable `gorm:"foreignKey:AppID;references:AppID;constraint:LiteLLM_AppCustomerMemberTable_app_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
}

func (LiteLLMAppTable) TableName() string {
	return "LiteLLM_AppTable"
}

func (m *LiteLLMAppTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.AppID == "" {
		m.AppID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMAppTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMAppCustomerOrgTable struct {
	AppID                   string                            `gorm:"column:app_id;primaryKey" json:"app_id"`
	CustomerOrgID           string                            `gorm:"column:customer_org_id;primaryKey" json:"customer_org_id"`
	Spend                   float64                           `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	SpendResetWindow        *string                           `gorm:"column:spend_reset_window" json:"spend_reset_window"`
	TierBudgetID            *string                           `gorm:"column:tier_budget_id" json:"tier_budget_id"`
	BudgetID                *string                           `gorm:"column:budget_id" json:"budget_id"`
	BudgetOverrideID        *string                           `gorm:"column:budget_override_id" json:"budget_override_id"`
	BudgetOverrideExpiresAt *DateTime                         `gorm:"column:budget_override_expires_at;type:timestamp(3)" json:"budget_override_expires_at"`
	CustomerMemberBudgetID  *string                           `gorm:"column:customer_member_budget_id" json:"customer_member_budget_id"`
	Budget                  *LiteLLMBudgetTable               `gorm:"foreignKey:BudgetID;references:BudgetID;belongsTo"`
	App                     *LiteLLMAppTable                  `gorm:"foreignKey:AppID;references:AppID;belongsTo"`
	CustomerOrg             *LiteLLMCustomerOrganizationTable `gorm:"foreignKey:CustomerOrgID;references:CustomerOrgID;belongsTo"`
	TierBudget              *LiteLLMBudgetTable               `gorm:"foreignKey:TierBudgetID;references:BudgetID;belongsTo"`
	BudgetOverride          *LiteLLMBudgetTable               `gorm:"foreignKey:BudgetOverrideID;references:BudgetID;belongsTo"`
	CustomerMemberBudget    *LiteLLMBudgetTable               `gorm:"foreignKey:CustomerMemberBudgetID;references:BudgetID;belongsTo"`
}

func (LiteLLMAppCustomerOrgTable) TableName() string {
	return "LiteLLM_AppCustomerOrgTable"
}

type LiteLLMAppCustomerMemberTable struct {
	AppID                   string                      `gorm:"column:app_id;primaryKey" json:"app_id"`
	CustomerMemberID        string                      `gorm:"column:customer_member_id;primaryKey" json:"customer_member_id"`
	Spend                   float64                     `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	SpendResetWindow        *string                     `gorm:"column:spend_reset_window" json:"spend_reset_window"`
	BudgetOverrideID        *string                     `gorm:"column:budget_override_id" json:"budget_override_id"`
	BudgetID                *string                     `gorm:"column:budget_id" json:"budget_id"`
	BudgetOverrideExpiresAt *DateTime                   `gorm:"column:budget_override_expires_at;type:timestamp(3)" json:"budget_override_expires_at"`
	Budget                  *LiteLLMBudgetTable         `gorm:"foreignKey:BudgetID;references:BudgetID;belongsTo"`
	App                     *LiteLLMAppTable            `gorm:"foreignKey:AppID;references:AppID;belongsTo"`
	CustomerMember          *LiteLLMCustomerMemberTable `gorm:"foreignKey:CustomerMemberID;references:CustomerMemberID;belongsTo"`
	BudgetOverride          *LiteLLMBudgetTable         `gorm:"foreignKey:BudgetOverrideID;references:BudgetID;belongsTo"`
}

func (LiteLLMAppCustomerMemberTable) TableName() string {
	return "LiteLLM_AppCustomerMemberTable"
}

type LiteLLMCustomerOrganizationTable struct {
	Spend                   float64                           `gorm:"column:spend;index:LiteLLM_CustomerOrganizationTable_spend_idx;type:double precision;default:0;not null" json:"spend"`
	BudgetTemplateIds       ScalarList[string]                `gorm:"column:budget_template_ids;type:text[]" json:"budget_template_ids"`
	BudgetID                *string                           `gorm:"column:budget_id" json:"budget_id"`
	CustomerOrgID           string                            `gorm:"column:customer_org_id;primaryKey" json:"customer_org_id"`
	Alias                   *string                           `gorm:"column:alias" json:"alias"`
	DefaultBudgetTemplateID *string                           `gorm:"column:default_budget_template_id" json:"default_budget_template_id"`
	CreatedAt               DateTime                          `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy               string                            `gorm:"column:created_by;not null" json:"created_by"`
	UpdatedAt               DateTime                          `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy               string                            `gorm:"column:updated_by;not null" json:"updated_by"`
	Budget                  *LiteLLMBudgetTable               `gorm:"foreignKey:BudgetID;references:BudgetID;belongsTo"`
	DefaultBudgetTemplate   *LiteLLMBudgetTable               `gorm:"foreignKey:DefaultBudgetTemplateID;references:BudgetID;belongsTo"`
	AppGroups               []LiteLLMAppGroupCustomerOrgTable `gorm:"foreignKey:CustomerOrgID;references:CustomerOrgID;constraint:LiteLLM_AppGroupCustomerOrgTable_customer_org_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	Apps                    []LiteLLMAppCustomerOrgTable      `gorm:"foreignKey:CustomerOrgID;references:CustomerOrgID;constraint:LiteLLM_AppCustomerOrgTable_customer_org_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	Teams                   []LiteLLMCustomerTeamTable        `gorm:"foreignKey:ParentOrgID;references:CustomerOrgID;constraint:LiteLLM_CustomerTeamTable_parent_org_id_fkey,OnUpdate:CASCADE,OnDelete:RESTRICT"`
	Members                 []LiteLLMCustomerMemberTable      `gorm:"foreignKey:ParentOrgID;references:CustomerOrgID;constraint:LiteLLM_CustomerMemberTable_parent_org_id_fkey,OnUpdate:CASCADE,OnDelete:RESTRICT"`
}

func (LiteLLMCustomerOrganizationTable) TableName() string {
	return "LiteLLM_CustomerOrganizationTable"
}

func (m *LiteLLMCustomerOrganizationTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CustomerOrgID == "" {
		m.CustomerOrgID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMCustomerOrganizationTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMCustomerTeamTable struct {
	Spend                   float64                           `gorm:"column:spend;index:LiteLLM_CustomerTeamTable_spend_idx;type:double precision;default:0;not null" json:"spend"`
	SpendResetWindow        *string                           `gorm:"column:spend_reset_window" json:"spend_reset_window"`
	CustomerTeamID          string                            `gorm:"column:customer_team_id;primaryKey" json:"customer_team_id"`
	Alias                   *string                           `gorm:"column:alias" json:"alias"`
	ParentOrgID             string                            `gorm:"column:parent_org_id;index:LiteLLM_CustomerTeamTable_parent_org_id_idx;not null" json:"parent_org_id"`
	BudgetID                *string                           `gorm:"column:budget_id;index:LiteLLM_CustomerTeamTable_budget_id_idx" json:"budget_id"`
	BudgetOverrideID        *string                           `gorm:"column:budget_override_id;index:LiteLLM_CustomerTeamTable_budget_override_id_idx" json:"budget_override_id"`
	BudgetOverrideExpiresAt *DateTime                         `gorm:"column:budget_override_expires_at;type:timestamp(3)" json:"budget_override_expires_at"`
	CreatedAt               DateTime                          `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy               string                            `gorm:"column:created_by;not null" json:"created_by"`
	UpdatedAt               DateTime                          `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy               string                            `gorm:"column:updated_by;not null" json:"updated_by"`
	ParentOrg               *LiteLLMCustomerOrganizationTable `gorm:"foreignKey:ParentOrgID;references:CustomerOrgID;belongsTo"`
	Budget                  *LiteLLMBudgetTable               `gorm:"foreignKey:BudgetID;references:BudgetID;belongsTo"`
	BudgetOverride          *LiteLLMBudgetTable               `gorm:"foreignKey:BudgetOverrideID;references:BudgetID;belongsTo"`
}

func (LiteLLMCustomerTeamTable) TableName() string {
	return "LiteLLM_CustomerTeamTable"
}

func (m *LiteLLMCustomerTeamTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CustomerTeamID == "" {
		m.CustomerTeamID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMCustomerTeamTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMCustomerMemberTable struct {
	Spend                   float64                                `gorm:"column:spend;index:LiteLLM_CustomerMemberTable_spend_idx;type:double precision;default:0;not null" json:"spend"`
	SpendResetWindow        *string                                `gorm:"column:spend_reset_window" json:"spend_reset_window"`
	CustomerMemberID        string                                 `gorm:"column:customer_member_id;primaryKey" json:"customer_member_id"`
	Alias                   *string                                `gorm:"column:alias" json:"alias"`
	ParentOrgID             string                                 `gorm:"column:parent_org_id;index:LiteLLM_CustomerMemberTable_parent_org_id_idx;not null" json:"parent_org_id"`
	ParentTeamIds           ScalarList[string]                     `gorm:"column:parent_team_ids;index:LiteLLM_CustomerMemberTable_parent_team_ids_idx,type:gin;type:text[]" json:"parent_team_ids"`
	BudgetID                *string                                `gorm:"column:budget_id;index:LiteLLM_CustomerMemberTable_budget_id_idx" json:"budget_id"`
	BudgetOverrideID        *string                                `gorm:"column:budget_override_id;index:LiteLLM_CustomerMemberTable_budget_override_id_idx" json:"budget_override_id"`
	BudgetOverrideExpiresAt *DateTime                              `gorm:"column:budget_override_expires_at;type:timestamp(3)" json:"budget_override_expires_at"`
	CreatedAt               DateTime                               `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy               string                                 `gorm:"column:created_by;not null" json:"created_by"`
	UpdatedAt               DateTime                               `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy               string                                 `gorm:"column:updated_by;not null" json:"updated_by"`
	ParentOrg               *LiteLLMCustomerOrganizationTable      `gorm:"foreignKey:ParentOrgID;references:CustomerOrgID;belongsTo"`
	Budget                  *LiteLLMBudgetTable                    `gorm:"foreignKey:BudgetID;references:BudgetID;belongsTo"`
	BudgetOverride          *LiteLLMBudgetTable                    `gorm:"foreignKey:BudgetOverrideID;references:BudgetID;belongsTo"`
	Apps                    []LiteLLMAppCustomerMemberTable        `gorm:"foreignKey:CustomerMemberID;references:CustomerMemberID;constraint:LiteLLM_AppCustomerMemberTable_customer_member_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	BudgetIncreaseRequests  []LiteLLMCustomerBudgetIncreaseRequest `gorm:"foreignKey:CustomerMemberID;references:CustomerMemberID;constraint:LiteLLM_CustomerBudgetIncreaseRequest_customer_member_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
}

func (LiteLLMCustomerMemberTable) TableName() string {
	return "LiteLLM_CustomerMemberTable"
}

func (m *LiteLLMCustomerMemberTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CustomerMemberID == "" {
		m.CustomerMemberID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMCustomerMemberTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMCustomerBudgetIncreaseRequest struct {
	RequestID          string                      `gorm:"column:request_id;primaryKey" json:"request_id"`
	CustomerMemberID   string                      `gorm:"column:customer_member_id;index:LiteLLM_CustomerBudgetIncreaseRequest_customer_member_id_idx;not null" json:"customer_member_id"`
	RequestedMaxBudget float64                     `gorm:"column:requested_max_budget;type:double precision;not null" json:"requested_max_budget"`
	ExpiresAt          *DateTime                   `gorm:"column:expires_at;type:timestamp(3)" json:"expires_at"`
	Reason             *string                     `gorm:"column:reason" json:"reason"`
	Status             *string                     `gorm:"column:status;index:LiteLLM_CustomerBudgetIncreaseRequest_status_idx;default:'pending_review';not null" json:"status"`
	SubmittedBy        string                      `gorm:"column:submitted_by;not null" json:"submitted_by"`
	SubmittedAt        DateTime                    `gorm:"column:submitted_at;type:timestamp(3);default:CURRENT_TIMESTAMP;not null" json:"submitted_at"`
	ReviewedBy         *string                     `gorm:"column:reviewed_by" json:"reviewed_by"`
	ReviewedAt         *DateTime                   `gorm:"column:reviewed_at;type:timestamp(3)" json:"reviewed_at"`
	ReviewNotes        *string                     `gorm:"column:review_notes" json:"review_notes"`
	CustomerMember     *LiteLLMCustomerMemberTable `gorm:"foreignKey:CustomerMemberID;references:CustomerMemberID;belongsTo"`
}

func (LiteLLMCustomerBudgetIncreaseRequest) TableName() string {
	return "LiteLLM_CustomerBudgetIncreaseRequest"
}

func (m *LiteLLMCustomerBudgetIncreaseRequest) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.RequestID == "" {
		m.RequestID = uuid.NewString()
	}
	if m.SubmittedAt.IsZero() {
		m.SubmittedAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMCredentialsTable struct {
	CredentialID     string         `gorm:"column:credential_id;primaryKey" json:"credential_id"`
	CredentialName   string         `gorm:"column:credential_name;uniqueIndex:LiteLLM_CredentialsTable_credential_name_key;not null" json:"credential_name"`
	DisplayName      *string        `gorm:"column:display_name" json:"display_name"`
	CredentialValues datatypes.JSON `gorm:"column:credential_values;not null" json:"credential_values"`
	CredentialInfo   datatypes.JSON `gorm:"column:credential_info" json:"credential_info"`
	CreatedAt        DateTime       `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy        string         `gorm:"column:created_by;not null" json:"created_by"`
	UpdatedAt        DateTime       `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy        string         `gorm:"column:updated_by;not null" json:"updated_by"`
}

func (LiteLLMCredentialsTable) TableName() string {
	return "LiteLLM_CredentialsTable"
}

func (m *LiteLLMCredentialsTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CredentialID == "" {
		m.CredentialID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMCredentialsTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMProxyModelTable struct {
	ModelID       string         `gorm:"column:model_id;primaryKey" json:"model_id"`
	ModelName     string         `gorm:"column:model_name;not null" json:"model_name"`
	LitellmParams datatypes.JSON `gorm:"column:litellm_params;not null" json:"litellm_params"`
	ModelInfo     datatypes.JSON `gorm:"column:model_info" json:"model_info"`
	Blocked       bool           `gorm:"column:blocked;default:false;not null" json:"blocked"`
	CreatedAt     DateTime       `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy     string         `gorm:"column:created_by;not null" json:"created_by"`
	UpdatedAt     DateTime       `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy     string         `gorm:"column:updated_by;not null" json:"updated_by"`
}

func (LiteLLMProxyModelTable) TableName() string {
	return "LiteLLM_ProxyModelTable"
}

func (m *LiteLLMProxyModelTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ModelID == "" {
		m.ModelID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMProxyModelTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMAgentsTable struct {
	AgentID            string                        `gorm:"column:agent_id;primaryKey" json:"agent_id"`
	AgentName          string                        `gorm:"column:agent_name;uniqueIndex:LiteLLM_AgentsTable_agent_name_key;not null" json:"agent_name"`
	LitellmParams      datatypes.JSON                `gorm:"column:litellm_params" json:"litellm_params"`
	AgentCardParams    datatypes.JSON                `gorm:"column:agent_card_params;not null" json:"agent_card_params"`
	StaticHeaders      datatypes.JSON                `gorm:"column:static_headers;default:'{}'" json:"static_headers"`
	ExtraHeaders       ScalarList[string]            `gorm:"column:extra_headers;type:text[]" json:"extra_headers"`
	KillSwitch         datatypes.JSON                `gorm:"column:kill_switch" json:"kill_switch"`
	AgentAccessGroups  ScalarList[string]            `gorm:"column:agent_access_groups;type:text[]" json:"agent_access_groups"`
	AccessGroupIds     ScalarList[string]            `gorm:"column:access_group_ids;type:text[]" json:"access_group_ids"`
	ObjectPermissionID *string                       `gorm:"column:object_permission_id" json:"object_permission_id"`
	Spend              float64                       `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	IdentityManaged    bool                          `gorm:"column:identity_managed;default:false;not null" json:"identity_managed"`
	Enabled            *bool                         `gorm:"column:enabled;default:true;not null" json:"enabled"`
	ExecutionMode      *string                       `gorm:"column:execution_mode;default:'autonomous';not null" json:"execution_mode"`
	TpmLimit           *int                          `gorm:"column:tpm_limit;size:32" json:"tpm_limit"`
	RpmLimit           *int                          `gorm:"column:rpm_limit;size:32" json:"rpm_limit"`
	SessionTpmLimit    *int                          `gorm:"column:session_tpm_limit;size:32" json:"session_tpm_limit"`
	SessionRpmLimit    *int                          `gorm:"column:session_rpm_limit;size:32" json:"session_rpm_limit"`
	CreatedAt          DateTime                      `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy          string                        `gorm:"column:created_by;not null" json:"created_by"`
	UpdatedAt          DateTime                      `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy          string                        `gorm:"column:updated_by;not null" json:"updated_by"`
	ObjectPermission   *LiteLLMObjectPermissionTable `gorm:"foreignKey:ObjectPermissionID;references:ObjectPermissionID;belongsTo"`
	RetiredIdentities  []LiteLLMRetiredAgentIdentity `gorm:"foreignKey:AgentID;references:AgentID;constraint:LiteLLM_RetiredAgentIdentity_agent_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	Identity           *LiteLLMAgentIdentity         `gorm:"foreignKey:AgentID;references:AgentID;constraint:LiteLLM_AgentIdentity_agent_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
}

func (LiteLLMAgentsTable) TableName() string {
	return "LiteLLM_AgentsTable"
}

func (m *LiteLLMAgentsTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.AgentID == "" {
		m.AgentID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMAgentsTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMAgentRevision struct {
	ID            string    `gorm:"column:id;primaryKey;index:LiteLLM_AgentRevision_kind_created_at_id_idx,priority:3;index:LiteLLM_AgentRevision_kind_status_created_at_id_idx,priority:4;index:LiteLLM_AgentRevision_kind_created_by_created_at_id_idx,priority:4;index:LiteLLM_AgentRevision_kind_created_by_status_created_at_id_idx,priority:5;index:LiteLLM_AgentRevision_kind_resource_id_created_at_id_idx,priority:4" json:"id"`
	ResourceType  *string   `gorm:"column:resource_type;uniqueIndex:LiteLLM_AgentRevision_resource_type_resource_id_version_key,priority:1;default:'agent';not null" json:"resource_type"`
	ResourceID    string    `gorm:"column:resource_id;uniqueIndex:LiteLLM_AgentRevision_resource_type_resource_id_version_key,priority:2;index:LiteLLM_AgentRevision_kind_resource_id_created_at_id_idx,priority:2;not null" json:"resource_id"`
	TeamID        *string   `gorm:"column:team_id" json:"team_id"`
	TeamCreatedAt *DateTime `gorm:"column:team_created_at;type:timestamptz(3)" json:"team_created_at"`
	Kind          string    `gorm:"column:kind;index:LiteLLM_AgentRevision_kind_created_at_id_idx,priority:1;index:LiteLLM_AgentRevision_kind_status_created_at_id_idx,priority:1;index:LiteLLM_AgentRevision_kind_created_by_created_at_id_idx,priority:1;index:LiteLLM_AgentRevision_kind_created_by_status_created_at_id_idx,priority:1;index:LiteLLM_AgentRevision_kind_resource_id_created_at_id_idx,priority:1;not null" json:"kind"`
	MadeFrom      *int      `gorm:"column:made_from;size:32" json:"made_from"`
	Version       *int      `gorm:"column:version;uniqueIndex:LiteLLM_AgentRevision_resource_type_resource_id_version_key,priority:3;size:32" json:"version"`
	RestoredFrom  *int      `gorm:"column:restored_from;size:32" json:"restored_from"`
	Status        string    `gorm:"column:status;index:LiteLLM_AgentRevision_kind_status_created_at_id_idx,priority:2;index:LiteLLM_AgentRevision_kind_created_by_status_created_at_id_idx,priority:3;not null" json:"status"`
	CreatedBy     string    `gorm:"column:created_by;index:LiteLLM_AgentRevision_kind_created_by_created_at_id_idx,priority:2;index:LiteLLM_AgentRevision_kind_created_by_status_created_at_id_idx,priority:2;not null" json:"created_by"`
	CreatedAt     DateTime  `gorm:"column:created_at;index:LiteLLM_AgentRevision_kind_created_at_id_idx,priority:2;index:LiteLLM_AgentRevision_kind_status_created_at_id_idx,priority:3;index:LiteLLM_AgentRevision_kind_created_by_created_at_id_idx,priority:3;index:LiteLLM_AgentRevision_kind_created_by_status_created_at_id_idx,priority:4;index:LiteLLM_AgentRevision_kind_resource_id_created_at_id_idx,priority:3;type:timestamptz(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	DecidedBy     *string   `gorm:"column:decided_by" json:"decided_by"`
	DecidedAt     *DateTime `gorm:"column:decided_at;type:timestamptz(3)" json:"decided_at"`
	Note          *string   `gorm:"column:note;type:varchar(2000)" json:"note"`
	Config        *string   `gorm:"column:config" json:"config"`
}

func (LiteLLMAgentRevision) TableName() string {
	return "LiteLLM_AgentRevision"
}

func (m *LiteLLMAgentRevision) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMAgentIdentity struct {
	AgentID             string              `gorm:"column:agent_id;primaryKey" json:"agent_id"`
	Active              *bool               `gorm:"column:active;default:true;not null" json:"active"`
	Provider            string              `gorm:"column:provider;uniqueIndex:LiteLLM_AgentIdentity_provider_tenant_id_client_id_key,priority:1;uniqueIndex:LiteLLM_AgentIdentity_provider_tenant_workload_principal_key,priority:1;not null" json:"provider"`
	Issuer              string              `gorm:"column:issuer;uniqueIndex:LiteLLM_AgentIdentity_issuer_service_principal_id_key,priority:1;not null" json:"issuer"`
	TenantID            string              `gorm:"column:tenant_id;uniqueIndex:LiteLLM_AgentIdentity_provider_tenant_id_client_id_key,priority:2;uniqueIndex:LiteLLM_AgentIdentity_provider_tenant_workload_principal_key,priority:2;not null" json:"tenant_id"`
	ClientID            string              `gorm:"column:client_id;uniqueIndex:LiteLLM_AgentIdentity_provider_tenant_id_client_id_key,priority:3;not null" json:"client_id"`
	ServicePrincipalID  *string             `gorm:"column:service_principal_id;uniqueIndex:LiteLLM_AgentIdentity_issuer_service_principal_id_key,priority:2" json:"service_principal_id"`
	WorkloadPrincipalID *string             `gorm:"column:workload_principal_id;uniqueIndex:LiteLLM_AgentIdentity_provider_tenant_workload_principal_key,priority:3" json:"workload_principal_id"`
	RequiredRoles       ScalarList[string]  `gorm:"column:required_roles;type:text[]" json:"required_roles"`
	RequiredScopes      ScalarList[string]  `gorm:"column:required_scopes;type:text[]" json:"required_scopes"`
	Revision            string              `gorm:"column:revision;not null" json:"revision"`
	LastAuthenticatedAt *DateTime           `gorm:"column:last_authenticated_at;type:timestamp(3)" json:"last_authenticated_at"`
	Agent               *LiteLLMAgentsTable `gorm:"foreignKey:AgentID;references:AgentID;belongsTo"`
}

func (LiteLLMAgentIdentity) TableName() string {
	return "LiteLLM_AgentIdentity"
}

func (m *LiteLLMAgentIdentity) BeforeCreate(_ *gorm.DB) error {
	if m.Revision == "" {
		m.Revision = uuid.NewString()
	}
	return nil
}

type LiteLLMRetiredAgentIdentity struct {
	BindingID string              `gorm:"column:binding_id;primaryKey" json:"binding_id"`
	AgentID   *string             `gorm:"column:agent_id" json:"agent_id"`
	Provider  string              `gorm:"column:provider;uniqueIndex:LiteLLM_RetiredAgentIdentity_provider_tenant_id_client_id_key,priority:1;not null" json:"provider"`
	Issuer    string              `gorm:"column:issuer;not null" json:"issuer"`
	TenantID  string              `gorm:"column:tenant_id;uniqueIndex:LiteLLM_RetiredAgentIdentity_provider_tenant_id_client_id_key,priority:2;not null" json:"tenant_id"`
	ClientID  string              `gorm:"column:client_id;uniqueIndex:LiteLLM_RetiredAgentIdentity_provider_tenant_id_client_id_key,priority:3;not null" json:"client_id"`
	Agent     *LiteLLMAgentsTable `gorm:"foreignKey:AgentID;references:AgentID;belongsTo"`
}

func (LiteLLMRetiredAgentIdentity) TableName() string {
	return "LiteLLM_RetiredAgentIdentity"
}

func (m *LiteLLMRetiredAgentIdentity) BeforeCreate(_ *gorm.DB) error {
	if m.BindingID == "" {
		m.BindingID = uuid.NewString()
	}
	return nil
}

type LiteLLMRetiredAgent struct {
	OriginalAgentID string   `gorm:"column:original_agent_id;primaryKey" json:"original_agent_id"`
	RetiredAt       DateTime `gorm:"column:retired_at;type:timestamp(3);default:CURRENT_TIMESTAMP;not null" json:"retired_at"`
}

func (LiteLLMRetiredAgent) TableName() string {
	return "LiteLLM_RetiredAgent"
}

func (m *LiteLLMRetiredAgent) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.RetiredAt.IsZero() {
		m.RetiredAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMVerifiedSubject struct {
	SubjectID   string            `gorm:"column:subject_id;primaryKey" json:"subject_id"`
	Issuer      string            `gorm:"column:issuer;uniqueIndex:LiteLLM_VerifiedSubject_issuer_tenant_id_oid_key,priority:1;not null" json:"issuer"`
	TenantID    string            `gorm:"column:tenant_id;uniqueIndex:LiteLLM_VerifiedSubject_issuer_tenant_id_oid_key,priority:2;not null" json:"tenant_id"`
	Oid         string            `gorm:"column:oid;uniqueIndex:LiteLLM_VerifiedSubject_issuer_tenant_id_oid_key,priority:3;not null" json:"oid"`
	Kind        *string           `gorm:"column:kind;default:'human';not null" json:"kind"`
	UserID      *string           `gorm:"column:user_id;index:LiteLLM_VerifiedSubject_user_id_idx" json:"user_id"`
	VerifiedVia *string           `gorm:"column:verified_via;default:'sso_interactive';not null" json:"verified_via"`
	VerifiedAt  DateTime          `gorm:"column:verified_at;type:timestamp(3);default:CURRENT_TIMESTAMP;not null" json:"verified_at"`
	User        *LiteLLMUserTable `gorm:"foreignKey:UserID;references:UserID;belongsTo"`
}

func (LiteLLMVerifiedSubject) TableName() string {
	return "LiteLLM_VerifiedSubject"
}

func (m *LiteLLMVerifiedSubject) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.SubjectID == "" {
		m.SubjectID = uuid.NewString()
	}
	if m.VerifiedAt.IsZero() {
		m.VerifiedAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMOrganizationTable struct {
	OrganizationID     string                           `gorm:"column:organization_id;primaryKey" json:"organization_id"`
	OrganizationAlias  string                           `gorm:"column:organization_alias;not null" json:"organization_alias"`
	BudgetID           string                           `gorm:"column:budget_id;not null" json:"budget_id"`
	Metadata           datatypes.JSON                   `gorm:"column:metadata;default:'{}';not null" json:"metadata"`
	Models             ScalarList[string]               `gorm:"column:models;type:text[]" json:"models"`
	Spend              float64                          `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	ModelSpend         datatypes.JSON                   `gorm:"column:model_spend;default:'{}';not null" json:"model_spend"`
	ObjectPermissionID *string                          `gorm:"column:object_permission_id" json:"object_permission_id"`
	CreatedAt          DateTime                         `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy          string                           `gorm:"column:created_by;not null" json:"created_by"`
	UpdatedAt          DateTime                         `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy          string                           `gorm:"column:updated_by;not null" json:"updated_by"`
	LitellmBudgetTable *LiteLLMBudgetTable              `gorm:"foreignKey:BudgetID;references:BudgetID;belongsTo"`
	ObjectPermission   *LiteLLMObjectPermissionTable    `gorm:"foreignKey:ObjectPermissionID;references:ObjectPermissionID;belongsTo"`
	ThresholdEmails    []LiteLLMOrganizationBudgetEmail `gorm:"foreignKey:OrganizationID;references:OrganizationID;constraint:LiteLLM_OrganizationBudgetEmail_organization_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	Teams              []LiteLLMTeamTable               `gorm:"foreignKey:OrganizationID;references:OrganizationID;constraint:LiteLLM_TeamTable_organization_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	Users              []LiteLLMUserTable               `gorm:"foreignKey:OrganizationID;references:OrganizationID;constraint:LiteLLM_UserTable_organization_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	Keys               []LiteLLMVerificationToken       `gorm:"foreignKey:OrganizationID;references:OrganizationID;constraint:LiteLLM_VerificationToken_organization_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	Members            []LiteLLMOrganizationMembership  `gorm:"foreignKey:OrganizationID;references:OrganizationID;constraint:LiteLLM_OrganizationMembership_organization_id_fkey,OnUpdate:CASCADE,OnDelete:RESTRICT"`
}

func (LiteLLMOrganizationTable) TableName() string {
	return "LiteLLM_OrganizationTable"
}

func (m *LiteLLMOrganizationTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.OrganizationID == "" {
		m.OrganizationID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMOrganizationTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMModelTable struct {
	ID           int               `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	ModelAliases datatypes.JSON    `gorm:"column:aliases" json:"aliases"`
	CreatedAt    DateTime          `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy    string            `gorm:"column:created_by;not null" json:"created_by"`
	UpdatedAt    DateTime          `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy    string            `gorm:"column:updated_by;not null" json:"updated_by"`
	Team         *LiteLLMTeamTable `gorm:"foreignKey:ModelID;constraint:LiteLLM_TeamTable_model_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
}

func (LiteLLMModelTable) TableName() string {
	return "LiteLLM_ModelTable"
}

func (m *LiteLLMModelTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMModelTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMTeamTable struct {
	TeamID                   string                        `gorm:"column:team_id;primaryKey" json:"team_id"`
	TeamAlias                *string                       `gorm:"column:team_alias;index:LiteLLM_TeamTable_team_alias_idx" json:"team_alias"`
	OrganizationID           *string                       `gorm:"column:organization_id;index:LiteLLM_TeamTable_organization_id_idx" json:"organization_id"`
	ObjectPermissionID       *string                       `gorm:"column:object_permission_id" json:"object_permission_id"`
	Admins                   ScalarList[string]            `gorm:"column:admins;type:text[]" json:"admins"`
	Members                  ScalarList[string]            `gorm:"column:members;type:text[]" json:"members"`
	MembersWithRoles         datatypes.JSON                `gorm:"column:members_with_roles;default:'{}';not null" json:"members_with_roles"`
	Metadata                 datatypes.JSON                `gorm:"column:metadata;default:'{}';not null" json:"metadata"`
	MaxBudget                *float64                      `gorm:"column:max_budget;type:double precision" json:"max_budget"`
	SoftBudget               *float64                      `gorm:"column:soft_budget;type:double precision" json:"soft_budget"`
	Spend                    float64                       `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	Models                   ScalarList[string]            `gorm:"column:models;type:text[]" json:"models"`
	MaxParallelRequests      *int                          `gorm:"column:max_parallel_requests;size:32" json:"max_parallel_requests"`
	TpmLimit                 *int64                        `gorm:"column:tpm_limit" json:"tpm_limit"`
	RpmLimit                 *int64                        `gorm:"column:rpm_limit" json:"rpm_limit"`
	TpdLimit                 *int64                        `gorm:"column:tpd_limit" json:"tpd_limit"`
	BudgetDuration           *string                       `gorm:"column:budget_duration" json:"budget_duration"`
	BudgetResetAt            *DateTime                     `gorm:"column:budget_reset_at;type:timestamp(3)" json:"budget_reset_at"`
	Blocked                  bool                          `gorm:"column:blocked;default:false;not null" json:"blocked"`
	CreatedAt                DateTime                      `gorm:"column:created_at;index:LiteLLM_TeamTable_created_at_idx;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt                DateTime                      `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	ModelSpend               datatypes.JSON                `gorm:"column:model_spend;default:'{}';not null" json:"model_spend"`
	ModelMaxBudget           datatypes.JSON                `gorm:"column:model_max_budget;default:'{}';not null" json:"model_max_budget"`
	RouterSettings           datatypes.JSON                `gorm:"column:router_settings;default:'{}'" json:"router_settings"`
	TeamMemberPermissions    ScalarList[string]            `gorm:"column:team_member_permissions;type:text[]" json:"team_member_permissions"`
	AccessGroupIds           ScalarList[string]            `gorm:"column:access_group_ids;type:text[]" json:"access_group_ids"`
	Policies                 ScalarList[string]            `gorm:"column:policies;type:text[]" json:"policies"`
	DefaultTeamMemberModels  ScalarList[string]            `gorm:"column:default_team_member_models;type:text[]" json:"default_team_member_models"`
	BudgetLimits             datatypes.JSON                `gorm:"column:budget_limits" json:"budget_limits"`
	ModelID                  *int                          `gorm:"column:model_id;uniqueIndex:LiteLLM_TeamTable_model_id_key;size:32" json:"model_id"`
	AllowTeamGuardrailConfig bool                          `gorm:"column:allow_team_guardrail_config;default:false;not null" json:"allow_team_guardrail_config"`
	LitellmOrganizationTable *LiteLLMOrganizationTable     `gorm:"foreignKey:OrganizationID;references:OrganizationID;belongsTo"`
	LitellmModelTable        *LiteLLMModelTable            `gorm:"foreignKey:ModelID;belongsTo"`
	ObjectPermission         *LiteLLMObjectPermissionTable `gorm:"foreignKey:ObjectPermissionID;references:ObjectPermissionID;belongsTo"`
	Projects                 []LiteLLMProjectTable         `gorm:"foreignKey:TeamID;references:TeamID;constraint:LiteLLM_ProjectTable_team_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	Artifacts                []LiteLLMArtifactTable        `gorm:"foreignKey:TeamID;references:TeamID;constraint:LiteLLM_ArtifactTable_team_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
}

func (LiteLLMTeamTable) TableName() string {
	return "LiteLLM_TeamTable"
}

func (m *LiteLLMTeamTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.TeamID == "" {
		m.TeamID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMTeamTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMProjectTable struct {
	ProjectID          string                        `gorm:"column:project_id;primaryKey" json:"project_id"`
	ProjectAlias       *string                       `gorm:"column:project_alias" json:"project_alias"`
	Description        *string                       `gorm:"column:description" json:"description"`
	TeamID             *string                       `gorm:"column:team_id" json:"team_id"`
	BudgetID           *string                       `gorm:"column:budget_id" json:"budget_id"`
	Metadata           datatypes.JSON                `gorm:"column:metadata;default:'{}';not null" json:"metadata"`
	Models             ScalarList[string]            `gorm:"column:models;type:text[]" json:"models"`
	Spend              float64                       `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	ModelSpend         datatypes.JSON                `gorm:"column:model_spend;default:'{}';not null" json:"model_spend"`
	ModelRpmLimit      datatypes.JSON                `gorm:"column:model_rpm_limit;default:'{}';not null" json:"model_rpm_limit"`
	ModelTpmLimit      datatypes.JSON                `gorm:"column:model_tpm_limit;default:'{}';not null" json:"model_tpm_limit"`
	Blocked            bool                          `gorm:"column:blocked;default:false;not null" json:"blocked"`
	ObjectPermissionID *string                       `gorm:"column:object_permission_id" json:"object_permission_id"`
	CreatedAt          DateTime                      `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy          string                        `gorm:"column:created_by;not null" json:"created_by"`
	UpdatedAt          DateTime                      `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy          string                        `gorm:"column:updated_by;not null" json:"updated_by"`
	LitellmTeamTable   *LiteLLMTeamTable             `gorm:"foreignKey:TeamID;references:TeamID;belongsTo"`
	LitellmBudgetTable *LiteLLMBudgetTable           `gorm:"foreignKey:BudgetID;references:BudgetID;belongsTo"`
	ObjectPermission   *LiteLLMObjectPermissionTable `gorm:"foreignKey:ObjectPermissionID;references:ObjectPermissionID;belongsTo"`
	Keys               []LiteLLMVerificationToken    `gorm:"foreignKey:ProjectID;references:ProjectID;constraint:LiteLLM_VerificationToken_project_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
}

func (LiteLLMProjectTable) TableName() string {
	return "LiteLLM_ProjectTable"
}

func (m *LiteLLMProjectTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ProjectID == "" {
		m.ProjectID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMProjectTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMDeletedTeamTable struct {
	ID                       string             `gorm:"column:id;primaryKey" json:"id"`
	TeamID                   string             `gorm:"column:team_id;index:LiteLLM_DeletedTeamTable_team_id_idx;not null" json:"team_id"`
	TeamAlias                *string            `gorm:"column:team_alias;index:LiteLLM_DeletedTeamTable_team_alias_idx" json:"team_alias"`
	OrganizationID           *string            `gorm:"column:organization_id;index:LiteLLM_DeletedTeamTable_organization_id_idx" json:"organization_id"`
	ObjectPermissionID       *string            `gorm:"column:object_permission_id" json:"object_permission_id"`
	Admins                   ScalarList[string] `gorm:"column:admins;type:text[]" json:"admins"`
	Members                  ScalarList[string] `gorm:"column:members;type:text[]" json:"members"`
	MembersWithRoles         datatypes.JSON     `gorm:"column:members_with_roles;default:'{}';not null" json:"members_with_roles"`
	Metadata                 datatypes.JSON     `gorm:"column:metadata;default:'{}';not null" json:"metadata"`
	MaxBudget                *float64           `gorm:"column:max_budget;type:double precision" json:"max_budget"`
	SoftBudget               *float64           `gorm:"column:soft_budget;type:double precision" json:"soft_budget"`
	Spend                    float64            `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	Models                   ScalarList[string] `gorm:"column:models;type:text[]" json:"models"`
	MaxParallelRequests      *int               `gorm:"column:max_parallel_requests;size:32" json:"max_parallel_requests"`
	TpmLimit                 *int64             `gorm:"column:tpm_limit" json:"tpm_limit"`
	RpmLimit                 *int64             `gorm:"column:rpm_limit" json:"rpm_limit"`
	TpdLimit                 *int64             `gorm:"column:tpd_limit" json:"tpd_limit"`
	BudgetDuration           *string            `gorm:"column:budget_duration" json:"budget_duration"`
	BudgetResetAt            *DateTime          `gorm:"column:budget_reset_at;type:timestamp(3)" json:"budget_reset_at"`
	Blocked                  bool               `gorm:"column:blocked;default:false;not null" json:"blocked"`
	ModelSpend               datatypes.JSON     `gorm:"column:model_spend;default:'{}';not null" json:"model_spend"`
	ModelMaxBudget           datatypes.JSON     `gorm:"column:model_max_budget;default:'{}';not null" json:"model_max_budget"`
	RouterSettings           datatypes.JSON     `gorm:"column:router_settings;default:'{}'" json:"router_settings"`
	TeamMemberPermissions    ScalarList[string] `gorm:"column:team_member_permissions;type:text[]" json:"team_member_permissions"`
	AccessGroupIds           ScalarList[string] `gorm:"column:access_group_ids;type:text[]" json:"access_group_ids"`
	Policies                 ScalarList[string] `gorm:"column:policies;type:text[]" json:"policies"`
	ModelID                  *int               `gorm:"column:model_id;size:32" json:"model_id"`
	AllowTeamGuardrailConfig bool               `gorm:"column:allow_team_guardrail_config;default:false;not null" json:"allow_team_guardrail_config"`
	CreatedAt                *DateTime          `gorm:"column:created_at;index:LiteLLM_DeletedTeamTable_created_at_idx;type:timestamp(3);autoCreateTime:false" json:"created_at"`
	UpdatedAt                *DateTime          `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false" json:"updated_at"`
	DeletedAt                DateTime           `gorm:"column:deleted_at;index:LiteLLM_DeletedTeamTable_deleted_at_idx;type:timestamp(3);default:CURRENT_TIMESTAMP;not null" json:"deleted_at"`
	DeletedBy                *string            `gorm:"column:deleted_by" json:"deleted_by"`
	DeletedByAPIKey          *string            `gorm:"column:deleted_by_api_key" json:"deleted_by_api_key"`
	LitellmChangedBy         *string            `gorm:"column:litellm_changed_by" json:"litellm_changed_by"`
}

func (LiteLLMDeletedTeamTable) TableName() string {
	return "LiteLLM_DeletedTeamTable"
}

func (m *LiteLLMDeletedTeamTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.DeletedAt.IsZero() {
		m.DeletedAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMUserTable struct {
	RolloverMaxBudget        *float64                        `gorm:"column:rollover_max_budget;type:double precision" json:"rollover_max_budget"`
	RolloverCredit           *float64                        `gorm:"column:rollover_credit;type:double precision" json:"rollover_credit"`
	BudgetLimits             datatypes.JSON                  `gorm:"column:budget_limits" json:"budget_limits"`
	UserID                   string                          `gorm:"column:user_id;primaryKey" json:"user_id"`
	UserAlias                *string                         `gorm:"column:user_alias" json:"user_alias"`
	TeamID                   *string                         `gorm:"column:team_id" json:"team_id"`
	SsoUserID                *string                         `gorm:"column:sso_user_id;uniqueIndex:LiteLLM_UserTable_sso_user_id_key" json:"sso_user_id"`
	OrganizationID           *string                         `gorm:"column:organization_id" json:"organization_id"`
	ObjectPermissionID       *string                         `gorm:"column:object_permission_id" json:"object_permission_id"`
	Password                 *string                         `gorm:"column:password" json:"password"`
	PasswordResetRequired    *bool                           `gorm:"column:password_reset_required" json:"password_reset_required"`
	LastBreachCheckAt        *DateTime                       `gorm:"column:last_breach_check_at;type:timestamp(3)" json:"last_breach_check_at"`
	Teams                    ScalarList[string]              `gorm:"column:teams;type:text[]" json:"teams"`
	UserRole                 *string                         `gorm:"column:user_role" json:"user_role"`
	MaxBudget                *float64                        `gorm:"column:max_budget;type:double precision" json:"max_budget"`
	Spend                    float64                         `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	UserEmail                *string                         `gorm:"column:user_email" json:"user_email"`
	Models                   ScalarList[string]              `gorm:"column:models;type:text[]" json:"models"`
	Metadata                 datatypes.JSON                  `gorm:"column:metadata;default:'{}';not null" json:"metadata"`
	MaxParallelRequests      *int                            `gorm:"column:max_parallel_requests;size:32" json:"max_parallel_requests"`
	TpmLimit                 *int64                          `gorm:"column:tpm_limit" json:"tpm_limit"`
	RpmLimit                 *int64                          `gorm:"column:rpm_limit" json:"rpm_limit"`
	BudgetDuration           *string                         `gorm:"column:budget_duration" json:"budget_duration"`
	BudgetResetAt            *DateTime                       `gorm:"column:budget_reset_at;type:timestamp(3)" json:"budget_reset_at"`
	AllowedCacheControls     ScalarList[string]              `gorm:"column:allowed_cache_controls;type:text[]" json:"allowed_cache_controls"`
	Policies                 ScalarList[string]              `gorm:"column:policies;type:text[]" json:"policies"`
	ModelSpend               datatypes.JSON                  `gorm:"column:model_spend;default:'{}';not null" json:"model_spend"`
	ModelMaxBudget           datatypes.JSON                  `gorm:"column:model_max_budget;default:'{}';not null" json:"model_max_budget"`
	CreatedAt                *DateTime                       `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false" json:"created_at"`
	UpdatedAt                *DateTime                       `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false" json:"updated_at"`
	LitellmOrganizationTable *LiteLLMOrganizationTable       `gorm:"foreignKey:OrganizationID;references:OrganizationID;belongsTo"`
	ObjectPermission         *LiteLLMObjectPermissionTable   `gorm:"foreignKey:ObjectPermissionID;references:ObjectPermissionID;belongsTo"`
	VerifiedSubjects         []LiteLLMVerifiedSubject        `gorm:"foreignKey:UserID;references:UserID;constraint:LiteLLM_VerifiedSubject_user_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	OrganizationMemberships  []LiteLLMOrganizationMembership `gorm:"foreignKey:UserID;references:UserID;constraint:LiteLLM_OrganizationMembership_user_id_fkey,OnUpdate:CASCADE,OnDelete:RESTRICT"`
	InvitationsCreated       []LiteLLMInvitationLink         `gorm:"foreignKey:CreatedBy;references:UserID;constraint:LiteLLM_InvitationLink_created_by_fkey,OnUpdate:CASCADE,OnDelete:RESTRICT"`
	InvitationsUpdated       []LiteLLMInvitationLink         `gorm:"foreignKey:UpdatedBy;references:UserID;constraint:LiteLLM_InvitationLink_updated_by_fkey,OnUpdate:CASCADE,OnDelete:RESTRICT"`
	InvitationsUser          []LiteLLMInvitationLink         `gorm:"foreignKey:UserID;references:UserID;constraint:LiteLLM_InvitationLink_user_id_fkey,OnUpdate:CASCADE,OnDelete:RESTRICT"`
	Artifacts                []LiteLLMArtifactTable          `gorm:"foreignKey:UserID;references:UserID;constraint:LiteLLM_ArtifactTable_user_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	ArtifactShares           []LiteLLMArtifactShareTable     `gorm:"foreignKey:UserID;references:UserID;constraint:LiteLLM_ArtifactShareTable_user_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	ArtifactComments         []LiteLLMArtifactCommentTable   `gorm:"foreignKey:UserID;references:UserID;constraint:LiteLLM_ArtifactCommentTable_user_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
}

func (LiteLLMUserTable) TableName() string {
	return "LiteLLM_UserTable"
}

func (m *LiteLLMUserTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt == nil {
		m.CreatedAt = &DateTime{Time: now}
	}
	if m.UpdatedAt == nil {
		m.UpdatedAt = &DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMUserTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", &DateTime{Time: now})
	}
	return nil
}

type LiteLLMRole struct {
	RoleID      string             `gorm:"column:role_id;primaryKey" json:"role_id"`
	Name        string             `gorm:"column:name;uniqueIndex:LiteLLM_Role_name_key;not null" json:"name"`
	Description string             `gorm:"column:description;default:'';not null" json:"description"`
	Permissions ScalarList[string] `gorm:"column:permissions;type:text[]" json:"permissions"`
	Version     *int               `gorm:"column:version;size:32;default:1;not null" json:"version"`
	CreatedAt   DateTime           `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy   string             `gorm:"column:created_by;not null" json:"created_by"`
	UpdatedAt   DateTime           `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy   string             `gorm:"column:updated_by;not null" json:"updated_by"`
}

func (LiteLLMRole) TableName() string {
	return "LiteLLM_Role"
}

func (m *LiteLLMRole) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.RoleID == "" {
		m.RoleID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMRoleAssignment struct {
	UserID     string            `gorm:"column:user_id;primaryKey" json:"user_id"`
	RoleID     string            `gorm:"column:role_id;primaryKey;index:LiteLLM_RoleAssignment_role_id_idx" json:"role_id"`
	AssignedBy string            `gorm:"column:assigned_by;not null" json:"assigned_by"`
	CreatedAt  DateTime          `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	User       *LiteLLMUserTable `gorm:"foreignKey:UserID;references:UserID;belongsTo"`
}

func (LiteLLMRoleAssignment) TableName() string {
	return "LiteLLM_RoleAssignment"
}

func (m *LiteLLMRoleAssignment) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMObjectPermissionTable struct {
	ObjectPermissionID          string                     `gorm:"column:object_permission_id;primaryKey" json:"object_permission_id"`
	McpServers                  ScalarList[string]         `gorm:"column:mcp_servers;type:text[]" json:"mcp_servers"`
	McpAccessGroups             ScalarList[string]         `gorm:"column:mcp_access_groups;type:text[]" json:"mcp_access_groups"`
	McpToolPermissions          datatypes.JSON             `gorm:"column:mcp_tool_permissions" json:"mcp_tool_permissions"`
	VectorStores                ScalarList[string]         `gorm:"column:vector_stores;type:text[]" json:"vector_stores"`
	Agents                      ScalarList[string]         `gorm:"column:agents;type:text[]" json:"agents"`
	AgentAccessGroups           ScalarList[string]         `gorm:"column:agent_access_groups;type:text[]" json:"agent_access_groups"`
	Models                      ScalarList[string]         `gorm:"column:models;type:text[]" json:"models"`
	BlockedTools                ScalarList[string]         `gorm:"column:blocked_tools;type:text[]" json:"blocked_tools"`
	McpToolsets                 ScalarList[string]         `gorm:"column:mcp_toolsets;type:text[]" json:"mcp_toolsets"`
	SearchTools                 ScalarList[string]         `gorm:"column:search_tools;type:text[]" json:"search_tools"`
	McpToolSearchEnabled        *bool                      `gorm:"column:mcp_tool_search_enabled" json:"mcp_tool_search_enabled"`
	McpToolSearchRanking        *string                    `gorm:"column:mcp_tool_search_ranking" json:"mcp_tool_search_ranking"`
	McpToolSearchEmbeddingModel *string                    `gorm:"column:mcp_tool_search_embedding_model" json:"mcp_tool_search_embedding_model"`
	Skills                      ScalarList[string]         `gorm:"column:skills;type:text[]" json:"skills"`
	Apps                        ScalarList[string]         `gorm:"column:apps;type:text[]" json:"apps"`
	Teams                       []LiteLLMTeamTable         `gorm:"foreignKey:ObjectPermissionID;references:ObjectPermissionID;constraint:LiteLLM_TeamTable_object_permission_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	Projects                    []LiteLLMProjectTable      `gorm:"foreignKey:ObjectPermissionID;references:ObjectPermissionID;constraint:LiteLLM_ProjectTable_object_permission_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	VerificationTokens          []LiteLLMVerificationToken `gorm:"foreignKey:ObjectPermissionID;references:ObjectPermissionID;constraint:LiteLLM_VerificationToken_object_permission_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	Organizations               []LiteLLMOrganizationTable `gorm:"foreignKey:ObjectPermissionID;references:ObjectPermissionID;constraint:LiteLLM_OrganizationTable_object_permission_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	Users                       []LiteLLMUserTable         `gorm:"foreignKey:ObjectPermissionID;references:ObjectPermissionID;constraint:LiteLLM_UserTable_object_permission_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	EndUsers                    []LiteLLMEndUserTable      `gorm:"foreignKey:ObjectPermissionID;references:ObjectPermissionID;constraint:LiteLLM_EndUserTable_object_permission_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	AgentsTable                 []LiteLLMAgentsTable       `gorm:"foreignKey:ObjectPermissionID;references:ObjectPermissionID;constraint:LiteLLM_AgentsTable_object_permission_id_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
}

func (LiteLLMObjectPermissionTable) TableName() string {
	return "LiteLLM_ObjectPermissionTable"
}

func (m *LiteLLMObjectPermissionTable) BeforeCreate(_ *gorm.DB) error {
	if m.ObjectPermissionID == "" {
		m.ObjectPermissionID = uuid.NewString()
	}
	return nil
}

type LiteLLMMCPServerTable struct {
	ServerID                  string             `gorm:"column:server_id;primaryKey" json:"server_id"`
	ServerName                *string            `gorm:"column:server_name" json:"server_name"`
	Alias                     *string            `gorm:"column:alias" json:"alias"`
	Description               *string            `gorm:"column:description" json:"description"`
	Instructions              *string            `gorm:"column:instructions" json:"instructions"`
	URL                       *string            `gorm:"column:url" json:"url"`
	SpecPath                  *string            `gorm:"column:spec_path" json:"spec_path"`
	Transport                 *string            `gorm:"column:transport;default:'sse';not null" json:"transport"`
	AuthType                  *string            `gorm:"column:auth_type" json:"auth_type"`
	Credentials               datatypes.JSON     `gorm:"column:credentials;default:'{}'" json:"credentials"`
	CreatedAt                 *DateTime          `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false" json:"created_at"`
	CreatedBy                 *string            `gorm:"column:created_by" json:"created_by"`
	UpdatedAt                 *DateTime          `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false" json:"updated_at"`
	UpdatedBy                 *string            `gorm:"column:updated_by" json:"updated_by"`
	McpInfo                   datatypes.JSON     `gorm:"column:mcp_info;default:'{}'" json:"mcp_info"`
	McpAccessGroups           ScalarList[string] `gorm:"column:mcp_access_groups;type:text[]" json:"mcp_access_groups"`
	AllowedTools              ScalarList[string] `gorm:"column:allowed_tools;type:text[]" json:"allowed_tools"`
	ToolNameToDisplayName     datatypes.JSON     `gorm:"column:tool_name_to_display_name;default:'{}'" json:"tool_name_to_display_name"`
	ToolNameToDescription     datatypes.JSON     `gorm:"column:tool_name_to_description;default:'{}'" json:"tool_name_to_description"`
	PinnedTools               datatypes.JSON     `gorm:"column:pinned_tools;default:'{}'" json:"pinned_tools"`
	ExtraHeaders              ScalarList[string] `gorm:"column:extra_headers;type:text[]" json:"extra_headers"`
	StaticHeaders             datatypes.JSON     `gorm:"column:static_headers;default:'{}'" json:"static_headers"`
	EnvVars                   datatypes.JSON     `gorm:"column:env_vars;default:'[]'" json:"env_vars"`
	Status                    *string            `gorm:"column:status;default:'unknown'" json:"status"`
	LastHealthCheck           *DateTime          `gorm:"column:last_health_check;type:timestamp(3)" json:"last_health_check"`
	HealthCheckError          *string            `gorm:"column:health_check_error" json:"health_check_error"`
	Command                   *string            `gorm:"column:command" json:"command"`
	Args                      ScalarList[string] `gorm:"column:args;type:text[]" json:"args"`
	Env                       datatypes.JSON     `gorm:"column:env;default:'{}'" json:"env"`
	Issuer                    *string            `gorm:"column:issuer" json:"issuer"`
	AuthorizationURL          *string            `gorm:"column:authorization_url" json:"authorization_url"`
	TokenURL                  *string            `gorm:"column:token_url" json:"token_url"`
	RegistrationURL           *string            `gorm:"column:registration_url" json:"registration_url"`
	Oauth2Flow                *string            `gorm:"column:oauth2_flow" json:"oauth2_flow"`
	OauthIdentityBinding      datatypes.JSON     `gorm:"column:oauth_identity_binding" json:"oauth_identity_binding"`
	TokenExchangeEndpoint     *string            `gorm:"column:token_exchange_endpoint" json:"token_exchange_endpoint"`
	Audience                  *string            `gorm:"column:audience" json:"audience"`
	SubjectTokenType          *string            `gorm:"column:subject_token_type" json:"subject_token_type"`
	TokenExchangeProfile      *string            `gorm:"column:token_exchange_profile" json:"token_exchange_profile"`
	AllowAllKeys              bool               `gorm:"column:allow_all_keys;default:false;not null" json:"allow_all_keys"`
	AvailableOnPublicInternet *bool              `gorm:"column:available_on_public_internet;default:true;not null" json:"available_on_public_internet"`
	DelegateAuthToUpstream    bool               `gorm:"column:delegate_auth_to_upstream;default:false;not null" json:"delegate_auth_to_upstream"`
	OauthPassthrough          bool               `gorm:"column:oauth_passthrough;default:false;not null" json:"oauth_passthrough"`
	DcrBridge                 *bool              `gorm:"column:dcr_bridge" json:"dcr_bridge"`
	PerServerOauthDiscovery   bool               `gorm:"column:per_server_oauth_discovery;default:false;not null" json:"per_server_oauth_discovery"`
	ForwardClientMeta         bool               `gorm:"column:forward_client_meta;default:false;not null" json:"forward_client_meta"`
	IsByok                    bool               `gorm:"column:is_byok;default:false;not null" json:"is_byok"`
	ByokDescription           ScalarList[string] `gorm:"column:byok_description;type:text[]" json:"byok_description"`
	ByokAPIKeyHelpURL         *string            `gorm:"column:byok_api_key_help_url" json:"byok_api_key_help_url"`
	SourceURL                 *string            `gorm:"column:source_url" json:"source_url"`
	Timeout                   *float64           `gorm:"column:timeout;type:double precision" json:"timeout"`
	MaxConcurrentRequests     *int               `gorm:"column:max_concurrent_requests;size:32" json:"max_concurrent_requests"`
	Rpm                       *int               `gorm:"column:rpm;size:32" json:"rpm"`
	Events                    datatypes.JSON     `gorm:"column:events" json:"events"`
	ApprovalStatus            *string            `gorm:"column:approval_status;index:LiteLLM_MCPServerTable_approval_status_idx;default:'active'" json:"approval_status"`
	SubmittedBy               *string            `gorm:"column:submitted_by" json:"submitted_by"`
	SubmittedAt               *DateTime          `gorm:"column:submitted_at;type:timestamp(3)" json:"submitted_at"`
	ReviewedAt                *DateTime          `gorm:"column:reviewed_at;type:timestamp(3)" json:"reviewed_at"`
	ReviewNotes               *string            `gorm:"column:review_notes" json:"review_notes"`
}

func (LiteLLMMCPServerTable) TableName() string {
	return "LiteLLM_MCPServerTable"
}

func (m *LiteLLMMCPServerTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ServerID == "" {
		m.ServerID = uuid.NewString()
	}
	if m.CreatedAt == nil {
		m.CreatedAt = &DateTime{Time: now}
	}
	if m.UpdatedAt == nil {
		m.UpdatedAt = &DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMMCPServerTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", &DateTime{Time: now})
	}
	return nil
}

type LiteLLMMCPToolsetTable struct {
	ToolsetID   string         `gorm:"column:toolset_id;primaryKey" json:"toolset_id"`
	ToolsetName string         `gorm:"column:toolset_name;uniqueIndex:LiteLLM_MCPToolsetTable_toolset_name_key;not null" json:"toolset_name"`
	Description *string        `gorm:"column:description" json:"description"`
	Tools       datatypes.JSON `gorm:"column:tools;default:'[]';not null" json:"tools"`
	CreatedAt   DateTime       `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy   *string        `gorm:"column:created_by" json:"created_by"`
	UpdatedAt   DateTime       `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy   *string        `gorm:"column:updated_by" json:"updated_by"`
}

func (LiteLLMMCPToolsetTable) TableName() string {
	return "LiteLLM_MCPToolsetTable"
}

func (m *LiteLLMMCPToolsetTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ToolsetID == "" {
		m.ToolsetID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMMCPToolsetTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMMCPUserCredentials struct {
	ID            string   `gorm:"column:id;primaryKey" json:"id"`
	UserID        string   `gorm:"column:user_id;uniqueIndex:LiteLLM_MCPUserCredentials_user_id_server_id_key,priority:1;not null" json:"user_id"`
	ServerID      string   `gorm:"column:server_id;uniqueIndex:LiteLLM_MCPUserCredentials_user_id_server_id_key,priority:2;not null" json:"server_id"`
	CredentialB64 string   `gorm:"column:credential_b64;not null" json:"credential_b64"`
	CreatedAt     DateTime `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt     DateTime `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMMCPUserCredentials) TableName() string {
	return "LiteLLM_MCPUserCredentials"
}

func (m *LiteLLMMCPUserCredentials) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMMCPUserCredentials) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMUserProviderCredentials struct {
	ID             string   `gorm:"column:id;primaryKey" json:"id"`
	UserID         string   `gorm:"column:user_id;uniqueIndex:LiteLLM_UserProviderCredentials_user_id_credential_name_key,priority:1;not null" json:"user_id"`
	CredentialName string   `gorm:"column:credential_name;uniqueIndex:LiteLLM_UserProviderCredentials_user_id_credential_name_key,priority:2;index:LiteLLM_UserProviderCredentials_credential_name_idx;not null" json:"credential_name"`
	Provider       string   `gorm:"column:provider;not null" json:"provider"`
	CredentialB64  string   `gorm:"column:credential_b64;not null" json:"credential_b64"`
	CreatedAt      DateTime `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt      DateTime `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMUserProviderCredentials) TableName() string {
	return "LiteLLM_UserProviderCredentials"
}

func (m *LiteLLMUserProviderCredentials) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMUserProviderCredentials) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMMCPUserEnvVars struct {
	ID        string   `gorm:"column:id;primaryKey" json:"id"`
	UserID    string   `gorm:"column:user_id;uniqueIndex:LiteLLM_MCPUserEnvVars_user_id_server_id_key,priority:1;index:LiteLLM_MCPUserEnvVars_user_id_idx;not null" json:"user_id"`
	ServerID  string   `gorm:"column:server_id;uniqueIndex:LiteLLM_MCPUserEnvVars_user_id_server_id_key,priority:2;index:LiteLLM_MCPUserEnvVars_server_id_idx;not null" json:"server_id"`
	ValuesB64 string   `gorm:"column:values_b64;not null" json:"values_b64"`
	CreatedAt DateTime `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt DateTime `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMMCPUserEnvVars) TableName() string {
	return "LiteLLM_MCPUserEnvVars"
}

func (m *LiteLLMMCPUserEnvVars) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMMCPUserEnvVars) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMMCPServerOAuthClient struct {
	ServerID    string         `gorm:"column:server_id;primaryKey" json:"server_id"`
	Credentials datatypes.JSON `gorm:"column:credentials" json:"credentials"`
	CreatedAt   DateTime       `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt   DateTime       `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMMCPServerOAuthClient) TableName() string {
	return "LiteLLM_MCPServerOAuthClient"
}

func (m *LiteLLMMCPServerOAuthClient) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMMCPServerOAuthClient) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMSSOIdentityAssertion struct {
	UserID       string   `gorm:"column:user_id;primaryKey" json:"user_id"`
	AssertionB64 string   `gorm:"column:assertion_b64;not null" json:"assertion_b64"`
	CreatedAt    DateTime `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt    DateTime `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMSSOIdentityAssertion) TableName() string {
	return "LiteLLM_SSOIdentityAssertion"
}

func (m *LiteLLMSSOIdentityAssertion) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMSSOIdentityAssertion) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMVerificationToken struct {
	KeyID                    *string                       `gorm:"column:key_id;uniqueIndex:LiteLLM_VerificationToken_key_id_key" json:"key_id"`
	Token                    string                        `gorm:"column:token;primaryKey" json:"token"`
	KeyName                  *string                       `gorm:"column:key_name" json:"key_name"`
	KeyAlias                 *string                       `gorm:"column:key_alias;index:LiteLLM_VerificationToken_key_alias_idx" json:"key_alias"`
	SoftBudgetCooldown       bool                          `gorm:"column:soft_budget_cooldown;default:false;not null" json:"soft_budget_cooldown"`
	Spend                    float64                       `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	TotalSpend               float64                       `gorm:"column:total_spend;type:double precision;default:0;not null" json:"total_spend"`
	Expires                  *DateTime                     `gorm:"column:expires;index:LiteLLM_VerificationToken_budget_reset_at_expires_idx,priority:2;type:timestamp(3)" json:"expires"`
	Models                   ScalarList[string]            `gorm:"column:models;type:text[]" json:"models"`
	Aliases                  datatypes.JSON                `gorm:"column:aliases;default:'{}';not null" json:"aliases"`
	Config                   datatypes.JSON                `gorm:"column:config;default:'{}';not null" json:"config"`
	RouterSettings           datatypes.JSON                `gorm:"column:router_settings;default:'{}'" json:"router_settings"`
	UserID                   *string                       `gorm:"column:user_id;index:LiteLLM_VerificationToken_user_id_team_id_idx,priority:1" json:"user_id"`
	TeamID                   *string                       `gorm:"column:team_id;index:LiteLLM_VerificationToken_user_id_team_id_idx,priority:2;index:LiteLLM_VerificationToken_team_id_idx" json:"team_id"`
	AgentID                  *string                       `gorm:"column:agent_id" json:"agent_id"`
	ProjectID                *string                       `gorm:"column:project_id;index:LiteLLM_VerificationToken_project_id_idx" json:"project_id"`
	Permissions              datatypes.JSON                `gorm:"column:permissions;default:'{}';not null" json:"permissions"`
	MaxParallelRequests      *int                          `gorm:"column:max_parallel_requests;size:32" json:"max_parallel_requests"`
	Metadata                 datatypes.JSON                `gorm:"column:metadata;default:'{}';not null" json:"metadata"`
	Blocked                  *bool                         `gorm:"column:blocked" json:"blocked"`
	TpmLimit                 *int64                        `gorm:"column:tpm_limit" json:"tpm_limit"`
	RpmLimit                 *int64                        `gorm:"column:rpm_limit" json:"rpm_limit"`
	TpdLimit                 *int64                        `gorm:"column:tpd_limit" json:"tpd_limit"`
	MaxBudget                *float64                      `gorm:"column:max_budget;type:double precision" json:"max_budget"`
	BudgetDuration           *string                       `gorm:"column:budget_duration" json:"budget_duration"`
	BudgetResetAt            *DateTime                     `gorm:"column:budget_reset_at;index:LiteLLM_VerificationToken_budget_reset_at_expires_idx,priority:1;type:timestamp(3)" json:"budget_reset_at"`
	AllowedCacheControls     ScalarList[string]            `gorm:"column:allowed_cache_controls;type:text[]" json:"allowed_cache_controls"`
	AllowedRoutes            ScalarList[string]            `gorm:"column:allowed_routes;type:text[]" json:"allowed_routes"`
	AllowedIps               ScalarList[string]            `gorm:"column:allowed_ips;type:text[]" json:"allowed_ips"`
	KeyType                  *string                       `gorm:"column:key_type" json:"key_type"`
	Policies                 ScalarList[string]            `gorm:"column:policies;type:text[]" json:"policies"`
	AccessGroupIds           ScalarList[string]            `gorm:"column:access_group_ids;type:text[]" json:"access_group_ids"`
	ModelSpend               datatypes.JSON                `gorm:"column:model_spend;default:'{}';not null" json:"model_spend"`
	ModelMaxBudget           datatypes.JSON                `gorm:"column:model_max_budget;default:'{}';not null" json:"model_max_budget"`
	BudgetFallbacks          datatypes.JSON                `gorm:"column:budget_fallbacks;default:'{}';not null" json:"budget_fallbacks"`
	BudgetID                 *string                       `gorm:"column:budget_id" json:"budget_id"`
	OrganizationID           *string                       `gorm:"column:organization_id" json:"organization_id"`
	ObjectPermissionID       *string                       `gorm:"column:object_permission_id" json:"object_permission_id"`
	CreatedAt                *DateTime                     `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false" json:"created_at"`
	CreatedBy                *string                       `gorm:"column:created_by" json:"created_by"`
	UpdatedAt                *DateTime                     `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false" json:"updated_at"`
	UpdatedBy                *string                       `gorm:"column:updated_by" json:"updated_by"`
	SettingsUpdatedAt        *DateTime                     `gorm:"column:settings_updated_at;type:timestamp(3)" json:"settings_updated_at"`
	LastActive               *DateTime                     `gorm:"column:last_active;type:timestamp(3)" json:"last_active"`
	RotationCount            *int                          `gorm:"column:rotation_count;size:32;default:0" json:"rotation_count"`
	AutoRotate               *bool                         `gorm:"column:auto_rotate;default:false" json:"auto_rotate"`
	RotationInterval         *string                       `gorm:"column:rotation_interval" json:"rotation_interval"`
	LastRotationAt           *DateTime                     `gorm:"column:last_rotation_at;type:timestamp(3)" json:"last_rotation_at"`
	KeyRotationAt            *DateTime                     `gorm:"column:key_rotation_at;type:timestamp(3)" json:"key_rotation_at"`
	BudgetLimits             datatypes.JSON                `gorm:"column:budget_limits" json:"budget_limits"`
	LitellmBudgetTable       *LiteLLMBudgetTable           `gorm:"foreignKey:BudgetID;references:BudgetID;belongsTo"`
	LitellmOrganizationTable *LiteLLMOrganizationTable     `gorm:"foreignKey:OrganizationID;references:OrganizationID;belongsTo"`
	LitellmProjectTable      *LiteLLMProjectTable          `gorm:"foreignKey:ProjectID;references:ProjectID;belongsTo"`
	ObjectPermission         *LiteLLMObjectPermissionTable `gorm:"foreignKey:ObjectPermissionID;references:ObjectPermissionID;belongsTo"`
	JwtKeyMappings           []LiteLLMJWTKeyMapping        `gorm:"foreignKey:Token;references:Token;constraint:LiteLLM_JWTKeyMapping_token_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
}

func (LiteLLMVerificationToken) TableName() string {
	return "LiteLLM_VerificationToken"
}

func (m *LiteLLMVerificationToken) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.KeyID == nil {
		generated := uuid.NewString()
		m.KeyID = &generated
	}
	if m.CreatedAt == nil {
		m.CreatedAt = &DateTime{Time: now}
	}
	if m.UpdatedAt == nil {
		m.UpdatedAt = &DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMVerificationToken) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", &DateTime{Time: now})
	}
	return nil
}

type LiteLLMJWTKeyMapping struct {
	ID                       string                    `gorm:"column:id;primaryKey" json:"id"`
	JwtIssuer                string                    `gorm:"column:jwt_issuer;uniqueIndex:LiteLLM_JWTKeyMapping_jwt_issuer_jwt_claim_name_jwt_claim_v_key,priority:1;index:LiteLLM_JWTKeyMapping_jwt_issuer_jwt_claim_name_jwt_claim_v_idx,priority:1;default:'';not null" json:"jwt_issuer"`
	JwtClaimName             string                    `gorm:"column:jwt_claim_name;uniqueIndex:LiteLLM_JWTKeyMapping_jwt_issuer_jwt_claim_name_jwt_claim_v_key,priority:2;index:LiteLLM_JWTKeyMapping_jwt_issuer_jwt_claim_name_jwt_claim_v_idx,priority:2;not null" json:"jwt_claim_name"`
	JwtClaimValue            string                    `gorm:"column:jwt_claim_value;uniqueIndex:LiteLLM_JWTKeyMapping_jwt_issuer_jwt_claim_name_jwt_claim_v_key,priority:3;index:LiteLLM_JWTKeyMapping_jwt_issuer_jwt_claim_name_jwt_claim_v_idx,priority:3;not null" json:"jwt_claim_value"`
	Token                    string                    `gorm:"column:token;not null" json:"token"`
	Description              *string                   `gorm:"column:description" json:"description"`
	IsActive                 *bool                     `gorm:"column:is_active;index:LiteLLM_JWTKeyMapping_jwt_issuer_jwt_claim_name_jwt_claim_v_idx,priority:4;default:true;not null" json:"is_active"`
	CreatedAt                DateTime                  `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy                *string                   `gorm:"column:created_by" json:"created_by"`
	UpdatedAt                DateTime                  `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy                *string                   `gorm:"column:updated_by" json:"updated_by"`
	LitellmVerificationToken *LiteLLMVerificationToken `gorm:"foreignKey:Token;references:Token;belongsTo"`
}

func (LiteLLMJWTKeyMapping) TableName() string {
	return "LiteLLM_JWTKeyMapping"
}

func (m *LiteLLMJWTKeyMapping) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMJWTKeyMapping) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMDeprecatedVerificationToken struct {
	ID            string   `gorm:"column:id;primaryKey" json:"id"`
	Token         string   `gorm:"column:token;uniqueIndex:LiteLLM_DeprecatedVerificationToken_token_key;index:LiteLLM_DeprecatedVerificationToken_token_revoke_at_idx,priority:1;not null" json:"token"`
	ActiveTokenID string   `gorm:"column:active_token_id;not null" json:"active_token_id"`
	RevokeAt      DateTime `gorm:"column:revoke_at;index:LiteLLM_DeprecatedVerificationToken_token_revoke_at_idx,priority:2;index:LiteLLM_DeprecatedVerificationToken_revoke_at_idx;type:timestamp(3);not null" json:"revoke_at"`
	CreatedAt     DateTime `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
}

func (LiteLLMDeprecatedVerificationToken) TableName() string {
	return "LiteLLM_DeprecatedVerificationToken"
}

func (m *LiteLLMDeprecatedVerificationToken) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMDeletedVerificationToken struct {
	KeyID                *string            `gorm:"column:key_id" json:"key_id"`
	ID                   string             `gorm:"column:id;primaryKey" json:"id"`
	Token                string             `gorm:"column:token;index:LiteLLM_DeletedVerificationToken_token_idx;not null" json:"token"`
	KeyName              *string            `gorm:"column:key_name" json:"key_name"`
	KeyAlias             *string            `gorm:"column:key_alias;index:LiteLLM_DeletedVerificationToken_key_alias_idx" json:"key_alias"`
	SoftBudgetCooldown   bool               `gorm:"column:soft_budget_cooldown;default:false;not null" json:"soft_budget_cooldown"`
	Spend                float64            `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	TotalSpend           float64            `gorm:"column:total_spend;type:double precision;default:0;not null" json:"total_spend"`
	Expires              *DateTime          `gorm:"column:expires;type:timestamp(3)" json:"expires"`
	Models               ScalarList[string] `gorm:"column:models;type:text[]" json:"models"`
	Aliases              datatypes.JSON     `gorm:"column:aliases;default:'{}';not null" json:"aliases"`
	Config               datatypes.JSON     `gorm:"column:config;default:'{}';not null" json:"config"`
	UserID               *string            `gorm:"column:user_id;index:LiteLLM_DeletedVerificationToken_user_id_idx" json:"user_id"`
	TeamID               *string            `gorm:"column:team_id;index:LiteLLM_DeletedVerificationToken_team_id_idx" json:"team_id"`
	AgentID              *string            `gorm:"column:agent_id" json:"agent_id"`
	ProjectID            *string            `gorm:"column:project_id;index:LiteLLM_DeletedVerificationToken_project_id_idx" json:"project_id"`
	Permissions          datatypes.JSON     `gorm:"column:permissions;default:'{}';not null" json:"permissions"`
	MaxParallelRequests  *int               `gorm:"column:max_parallel_requests;size:32" json:"max_parallel_requests"`
	Metadata             datatypes.JSON     `gorm:"column:metadata;default:'{}';not null" json:"metadata"`
	Blocked              *bool              `gorm:"column:blocked" json:"blocked"`
	TpmLimit             *int64             `gorm:"column:tpm_limit" json:"tpm_limit"`
	RpmLimit             *int64             `gorm:"column:rpm_limit" json:"rpm_limit"`
	TpdLimit             *int64             `gorm:"column:tpd_limit" json:"tpd_limit"`
	MaxBudget            *float64           `gorm:"column:max_budget;type:double precision" json:"max_budget"`
	BudgetDuration       *string            `gorm:"column:budget_duration" json:"budget_duration"`
	BudgetResetAt        *DateTime          `gorm:"column:budget_reset_at;type:timestamp(3)" json:"budget_reset_at"`
	AllowedCacheControls ScalarList[string] `gorm:"column:allowed_cache_controls;type:text[]" json:"allowed_cache_controls"`
	AllowedRoutes        ScalarList[string] `gorm:"column:allowed_routes;type:text[]" json:"allowed_routes"`
	AllowedIps           ScalarList[string] `gorm:"column:allowed_ips;type:text[]" json:"allowed_ips"`
	KeyType              *string            `gorm:"column:key_type" json:"key_type"`
	Policies             ScalarList[string] `gorm:"column:policies;type:text[]" json:"policies"`
	AccessGroupIds       ScalarList[string] `gorm:"column:access_group_ids;type:text[]" json:"access_group_ids"`
	ModelSpend           datatypes.JSON     `gorm:"column:model_spend;default:'{}';not null" json:"model_spend"`
	ModelMaxBudget       datatypes.JSON     `gorm:"column:model_max_budget;default:'{}';not null" json:"model_max_budget"`
	BudgetFallbacks      datatypes.JSON     `gorm:"column:budget_fallbacks;default:'{}';not null" json:"budget_fallbacks"`
	RouterSettings       datatypes.JSON     `gorm:"column:router_settings;default:'{}'" json:"router_settings"`
	BudgetID             *string            `gorm:"column:budget_id" json:"budget_id"`
	OrganizationID       *string            `gorm:"column:organization_id;index:LiteLLM_DeletedVerificationToken_organization_id_idx" json:"organization_id"`
	ObjectPermissionID   *string            `gorm:"column:object_permission_id" json:"object_permission_id"`
	CreatedAt            *DateTime          `gorm:"column:created_at;index:LiteLLM_DeletedVerificationToken_created_at_idx;type:timestamp(3);autoCreateTime:false" json:"created_at"`
	CreatedBy            *string            `gorm:"column:created_by" json:"created_by"`
	UpdatedAt            *DateTime          `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false" json:"updated_at"`
	UpdatedBy            *string            `gorm:"column:updated_by" json:"updated_by"`
	SettingsUpdatedAt    *DateTime          `gorm:"column:settings_updated_at;type:timestamp(3)" json:"settings_updated_at"`
	LastActive           *DateTime          `gorm:"column:last_active;type:timestamp(3)" json:"last_active"`
	RotationCount        *int               `gorm:"column:rotation_count;size:32;default:0" json:"rotation_count"`
	AutoRotate           *bool              `gorm:"column:auto_rotate;default:false" json:"auto_rotate"`
	RotationInterval     *string            `gorm:"column:rotation_interval" json:"rotation_interval"`
	LastRotationAt       *DateTime          `gorm:"column:last_rotation_at;type:timestamp(3)" json:"last_rotation_at"`
	KeyRotationAt        *DateTime          `gorm:"column:key_rotation_at;type:timestamp(3)" json:"key_rotation_at"`
	DeletedAt            DateTime           `gorm:"column:deleted_at;index:LiteLLM_DeletedVerificationToken_deleted_at_idx;type:timestamp(3);default:CURRENT_TIMESTAMP;not null" json:"deleted_at"`
	DeletedBy            *string            `gorm:"column:deleted_by" json:"deleted_by"`
	DeletedByAPIKey      *string            `gorm:"column:deleted_by_api_key" json:"deleted_by_api_key"`
	LitellmChangedBy     *string            `gorm:"column:litellm_changed_by" json:"litellm_changed_by"`
}

func (LiteLLMDeletedVerificationToken) TableName() string {
	return "LiteLLM_DeletedVerificationToken"
}

func (m *LiteLLMDeletedVerificationToken) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.DeletedAt.IsZero() {
		m.DeletedAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMEndUserTable struct {
	UserID             string                        `gorm:"column:user_id;primaryKey" json:"user_id"`
	Alias              *string                       `gorm:"column:alias" json:"alias"`
	Spend              float64                       `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	SpendResetWindow   *string                       `gorm:"column:spend_reset_window" json:"spend_reset_window"`
	AllowedModelRegion *string                       `gorm:"column:allowed_model_region" json:"allowed_model_region"`
	DefaultModel       *string                       `gorm:"column:default_model" json:"default_model"`
	Models             ScalarList[string]            `gorm:"column:models;type:text[]" json:"models"`
	BudgetID           *string                       `gorm:"column:budget_id" json:"budget_id"`
	ObjectPermissionID *string                       `gorm:"column:object_permission_id" json:"object_permission_id"`
	Blocked            bool                          `gorm:"column:blocked;default:false;not null" json:"blocked"`
	LitellmBudgetTable *LiteLLMBudgetTable           `gorm:"foreignKey:BudgetID;references:BudgetID;belongsTo"`
	ObjectPermission   *LiteLLMObjectPermissionTable `gorm:"foreignKey:ObjectPermissionID;references:ObjectPermissionID;belongsTo"`
}

func (LiteLLMEndUserTable) TableName() string {
	return "LiteLLM_EndUserTable"
}

type LiteLLMModelAccessGroupBudgetTable struct {
	AccessGroupName    string              `gorm:"column:access_group_name;primaryKey" json:"access_group_name"`
	Spend              float64             `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	BudgetID           *string             `gorm:"column:budget_id" json:"budget_id"`
	CreatedAt          DateTime            `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy          *string             `gorm:"column:created_by" json:"created_by"`
	UpdatedAt          DateTime            `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy          *string             `gorm:"column:updated_by" json:"updated_by"`
	LitellmBudgetTable *LiteLLMBudgetTable `gorm:"foreignKey:BudgetID;references:BudgetID;belongsTo"`
}

func (LiteLLMModelAccessGroupBudgetTable) TableName() string {
	return "LiteLLM_ModelAccessGroupBudgetTable"
}

func (m *LiteLLMModelAccessGroupBudgetTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMModelAccessGroupBudgetTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMTagTable struct {
	TagName            string              `gorm:"column:tag_name;primaryKey" json:"tag_name"`
	Description        *string             `gorm:"column:description" json:"description"`
	Models             ScalarList[string]  `gorm:"column:models;type:text[]" json:"models"`
	ModelInfo          datatypes.JSON      `gorm:"column:model_info" json:"model_info"`
	Spend              float64             `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	BudgetID           *string             `gorm:"column:budget_id" json:"budget_id"`
	CreatedAt          DateTime            `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy          *string             `gorm:"column:created_by" json:"created_by"`
	UpdatedAt          DateTime            `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	LitellmBudgetTable *LiteLLMBudgetTable `gorm:"foreignKey:BudgetID;references:BudgetID;belongsTo"`
}

func (LiteLLMTagTable) TableName() string {
	return "LiteLLM_TagTable"
}

func (m *LiteLLMTagTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMTagTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMConfig struct {
	ParamName      string         `gorm:"column:param_name;primaryKey" json:"param_name"`
	ParamValue     datatypes.JSON `gorm:"column:param_value" json:"param_value"`
	LastRunAt      *DateTime      `gorm:"column:last_run_at;type:timestamp(3)" json:"last_run_at"`
	ReloadRevision int64          `gorm:"column:reload_revision;default:0;not null" json:"reload_revision"`
}

func (LiteLLMConfig) TableName() string {
	return "LiteLLM_Config"
}

type LiteLLMSpendLogs struct {
	RequestID             string         `gorm:"column:request_id;primaryKey;index:LiteLLM_SpendLogs_startTime_request_id_idx,priority:2" json:"request_id"`
	CallType              string         `gorm:"column:call_type;not null" json:"call_type"`
	APIKey                string         `gorm:"column:api_key;index:LiteLLM_SpendLogs_api_key_startTime_idx,priority:1;default:'';not null" json:"api_key"`
	Spend                 float64        `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	TotalTokens           int            `gorm:"column:total_tokens;size:32;default:0;not null" json:"total_tokens"`
	PromptTokens          int            `gorm:"column:prompt_tokens;size:32;default:0;not null" json:"prompt_tokens"`
	CompletionTokens      int            `gorm:"column:completion_tokens;size:32;default:0;not null" json:"completion_tokens"`
	StartTime             DateTime       `gorm:"column:startTime;index:LiteLLM_SpendLogs_startTime_idx;index:LiteLLM_SpendLogs_startTime_request_id_idx,priority:1;index:LiteLLM_SpendLogs_api_key_startTime_idx,priority:2;type:timestamp(3);not null" json:"startTime"`
	EndTime               DateTime       `gorm:"column:endTime;type:timestamp(3);not null" json:"endTime"`
	RequestDurationMs     *int           `gorm:"column:request_duration_ms;size:32" json:"request_duration_ms"`
	CompletionStartTime   *DateTime      `gorm:"column:completionStartTime;type:timestamp(3)" json:"completionStartTime"`
	Model                 string         `gorm:"column:model;default:'';not null" json:"model"`
	ModelID               *string        `gorm:"column:model_id;default:''" json:"model_id"`
	ModelGroup            *string        `gorm:"column:model_group;default:''" json:"model_group"`
	CustomLlmProvider     *string        `gorm:"column:custom_llm_provider;default:''" json:"custom_llm_provider"`
	APIBase               *string        `gorm:"column:api_base;default:''" json:"api_base"`
	User                  *string        `gorm:"column:user;default:''" json:"user"`
	Metadata              datatypes.JSON `gorm:"column:metadata;default:'{}'" json:"metadata"`
	CacheHit              *string        `gorm:"column:cache_hit;default:''" json:"cache_hit"`
	CacheKey              *string        `gorm:"column:cache_key;default:''" json:"cache_key"`
	RequestTags           datatypes.JSON `gorm:"column:request_tags;default:'[]'" json:"request_tags"`
	TeamID                *string        `gorm:"column:team_id" json:"team_id"`
	OrganizationID        *string        `gorm:"column:organization_id" json:"organization_id"`
	EndUser               *string        `gorm:"column:end_user;index:LiteLLM_SpendLogs_end_user_idx" json:"end_user"`
	RequesterIPAddress    *string        `gorm:"column:requester_ip_address" json:"requester_ip_address"`
	Messages              datatypes.JSON `gorm:"column:messages;default:'{}'" json:"messages"`
	Response              datatypes.JSON `gorm:"column:response;default:'{}'" json:"response"`
	SessionID             *string        `gorm:"column:session_id;index:LiteLLM_SpendLogs_session_id_idx" json:"session_id"`
	Status                *string        `gorm:"column:status" json:"status"`
	McpNamespacedToolName *string        `gorm:"column:mcp_namespaced_tool_name" json:"mcp_namespaced_tool_name"`
	BillingAgentID        *string        `gorm:"column:billing_agent_id" json:"billing_agent_id"`
	AgentID               *string        `gorm:"column:agent_id" json:"agent_id"`
	ProxyServerRequest    datatypes.JSON `gorm:"column:proxy_server_request;default:'{}'" json:"proxy_server_request"`
	LitellmCallID         *string        `gorm:"column:litellm_call_id;index:LiteLLM_SpendLogs_litellm_call_id_idx" json:"litellm_call_id"`
	CreatedAt             DateTime       `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt             DateTime       `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMSpendLogs) TableName() string {
	return "LiteLLM_SpendLogs"
}

func (m *LiteLLMSpendLogs) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMSpendLogs) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMBudgetWindowSpend struct {
	EntityType     string   `gorm:"column:entity_type;primaryKey" json:"entity_type"`
	EntityID       string   `gorm:"column:entity_id;primaryKey" json:"entity_id"`
	WindowDuration string   `gorm:"column:window_duration;primaryKey" json:"window_duration"`
	WindowStart    DateTime `gorm:"column:window_start;type:timestamp(3);not null" json:"window_start"`
	Spend          float64  `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	CreatedAt      DateTime `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt      DateTime `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMBudgetWindowSpend) TableName() string {
	return "LiteLLM_BudgetWindowSpend"
}

func (m *LiteLLMBudgetWindowSpend) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMBudgetWindowSpend) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMErrorLogs struct {
	RequestID        string         `gorm:"column:request_id;primaryKey" json:"request_id"`
	StartTime        DateTime       `gorm:"column:startTime;type:timestamp(3);not null" json:"startTime"`
	EndTime          DateTime       `gorm:"column:endTime;type:timestamp(3);not null" json:"endTime"`
	APIBase          string         `gorm:"column:api_base;default:'';not null" json:"api_base"`
	ModelGroup       string         `gorm:"column:model_group;default:'';not null" json:"model_group"`
	LitellmModelName string         `gorm:"column:litellm_model_name;default:'';not null" json:"litellm_model_name"`
	ModelID          string         `gorm:"column:model_id;default:'';not null" json:"model_id"`
	RequestKwargs    datatypes.JSON `gorm:"column:request_kwargs;default:'{}';not null" json:"request_kwargs"`
	ExceptionType    string         `gorm:"column:exception_type;default:'';not null" json:"exception_type"`
	ExceptionString  string         `gorm:"column:exception_string;default:'';not null" json:"exception_string"`
	StatusCode       string         `gorm:"column:status_code;default:'';not null" json:"status_code"`
}

func (LiteLLMErrorLogs) TableName() string {
	return "LiteLLM_ErrorLogs"
}

func (m *LiteLLMErrorLogs) BeforeCreate(_ *gorm.DB) error {
	if m.RequestID == "" {
		m.RequestID = uuid.NewString()
	}
	return nil
}

type LiteLLMUserNotifications struct {
	RequestID     string             `gorm:"column:request_id;primaryKey" json:"request_id"`
	UserID        string             `gorm:"column:user_id;not null" json:"user_id"`
	Models        ScalarList[string] `gorm:"column:models;type:text[]" json:"models"`
	Justification string             `gorm:"column:justification;not null" json:"justification"`
	Status        string             `gorm:"column:status;not null" json:"status"`
}

func (LiteLLMUserNotifications) TableName() string {
	return "LiteLLM_UserNotifications"
}

type LiteLLMTeamMembership struct {
	RolloverCredit     *float64            `gorm:"column:rollover_credit;type:double precision" json:"rollover_credit"`
	UserID             string              `gorm:"column:user_id;primaryKey" json:"user_id"`
	TeamID             string              `gorm:"column:team_id;primaryKey" json:"team_id"`
	Spend              float64             `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	TotalSpend         float64             `gorm:"column:total_spend;type:double precision;default:0;not null" json:"total_spend"`
	BudgetID           *string             `gorm:"column:budget_id" json:"budget_id"`
	LitellmBudgetTable *LiteLLMBudgetTable `gorm:"foreignKey:BudgetID;references:BudgetID;belongsTo"`
}

func (LiteLLMTeamMembership) TableName() string {
	return "LiteLLM_TeamMembership"
}

type LiteLLMOrganizationMembership struct {
	UserID             string                    `gorm:"column:user_id;primaryKey;uniqueIndex:LiteLLM_OrganizationMembership_user_id_organization_id_key,priority:1" json:"user_id"`
	OrganizationID     string                    `gorm:"column:organization_id;primaryKey;uniqueIndex:LiteLLM_OrganizationMembership_user_id_organization_id_key,priority:2" json:"organization_id"`
	UserRole           *string                   `gorm:"column:user_role" json:"user_role"`
	Spend              *float64                  `gorm:"column:spend;type:double precision;default:0" json:"spend"`
	BudgetID           *string                   `gorm:"column:budget_id" json:"budget_id"`
	CreatedAt          *DateTime                 `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false" json:"created_at"`
	UpdatedAt          *DateTime                 `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false" json:"updated_at"`
	User               *LiteLLMUserTable         `gorm:"foreignKey:UserID;references:UserID;belongsTo"`
	Organization       *LiteLLMOrganizationTable `gorm:"foreignKey:OrganizationID;references:OrganizationID;belongsTo"`
	LitellmBudgetTable *LiteLLMBudgetTable       `gorm:"foreignKey:BudgetID;references:BudgetID;belongsTo"`
}

func (LiteLLMOrganizationMembership) TableName() string {
	return "LiteLLM_OrganizationMembership"
}

func (m *LiteLLMOrganizationMembership) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt == nil {
		m.CreatedAt = &DateTime{Time: now}
	}
	if m.UpdatedAt == nil {
		m.UpdatedAt = &DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMOrganizationMembership) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", &DateTime{Time: now})
	}
	return nil
}

type LiteLLMInvitationLink struct {
	ID                      string            `gorm:"column:id;primaryKey" json:"id"`
	UserID                  string            `gorm:"column:user_id;not null" json:"user_id"`
	IsAccepted              bool              `gorm:"column:is_accepted;default:false;not null" json:"is_accepted"`
	AcceptedAt              *DateTime         `gorm:"column:accepted_at;type:timestamp(3)" json:"accepted_at"`
	ExpiresAt               DateTime          `gorm:"column:expires_at;type:timestamp(3);not null" json:"expires_at"`
	CreatedAt               DateTime          `gorm:"column:created_at;type:timestamp(3);autoCreateTime:false;not null" json:"created_at"`
	CreatedBy               string            `gorm:"column:created_by;not null" json:"created_by"`
	UpdatedAt               DateTime          `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy               string            `gorm:"column:updated_by;not null" json:"updated_by"`
	LiteLLMUserTableUser    *LiteLLMUserTable `gorm:"foreignKey:UserID;references:UserID;belongsTo"`
	LiteLLMUserTableCreated *LiteLLMUserTable `gorm:"foreignKey:CreatedBy;references:UserID;belongsTo"`
	LiteLLMUserTableUpdated *LiteLLMUserTable `gorm:"foreignKey:UpdatedBy;references:UserID;belongsTo"`
}

func (LiteLLMInvitationLink) TableName() string {
	return "LiteLLM_InvitationLink"
}

func (m *LiteLLMInvitationLink) BeforeCreate(_ *gorm.DB) error {
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	return nil
}

type LiteLLMAuditLog struct {
	ID              string         `gorm:"column:id;primaryKey" json:"id"`
	UpdatedAt       DateTime       `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	ChangedBy       string         `gorm:"column:changed_by;default:'';not null" json:"changed_by"`
	ChangedByAPIKey string         `gorm:"column:changed_by_api_key;default:'';not null" json:"changed_by_api_key"`
	Action          string         `gorm:"column:action;not null" json:"action"`
	TableName_      string         `gorm:"column:table_name;not null" json:"table_name"`
	ObjectID        string         `gorm:"column:object_id;not null" json:"object_id"`
	BeforeValue     datatypes.JSON `gorm:"column:before_value" json:"before_value"`
	UpdatedValues   datatypes.JSON `gorm:"column:updated_values" json:"updated_values"`
}

func (LiteLLMAuditLog) TableName() string {
	return "LiteLLM_AuditLog"
}

func (m *LiteLLMAuditLog) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMDailyUserSpend struct {
	ID                                 string   `gorm:"column:id;primaryKey" json:"id"`
	UserID                             *string  `gorm:"column:user_id;uniqueIndex:LiteLLM_DailyUserSpend_user_id_date_api_key_model_custom_ll_key,priority:1;index:LiteLLM_DailyUserSpend_user_id_date_idx,priority:1" json:"user_id"`
	Date                               string   `gorm:"column:date;uniqueIndex:LiteLLM_DailyUserSpend_user_id_date_api_key_model_custom_ll_key,priority:2;index:LiteLLM_DailyUserSpend_date_idx;index:LiteLLM_DailyUserSpend_user_id_date_idx,priority:2;index:LiteLLM_DailyUserSpend_api_key_date_idx,priority:2;not null" json:"date"`
	APIKey                             string   `gorm:"column:api_key;uniqueIndex:LiteLLM_DailyUserSpend_user_id_date_api_key_model_custom_ll_key,priority:3;index:LiteLLM_DailyUserSpend_api_key_idx;index:LiteLLM_DailyUserSpend_api_key_date_idx,priority:1;not null" json:"api_key"`
	Model                              *string  `gorm:"column:model;uniqueIndex:LiteLLM_DailyUserSpend_user_id_date_api_key_model_custom_ll_key,priority:4;index:LiteLLM_DailyUserSpend_model_idx" json:"model"`
	ModelGroup                         *string  `gorm:"column:model_group" json:"model_group"`
	CustomLlmProvider                  *string  `gorm:"column:custom_llm_provider;uniqueIndex:LiteLLM_DailyUserSpend_user_id_date_api_key_model_custom_ll_key,priority:5" json:"custom_llm_provider"`
	McpNamespacedToolName              *string  `gorm:"column:mcp_namespaced_tool_name;uniqueIndex:LiteLLM_DailyUserSpend_user_id_date_api_key_model_custom_ll_key,priority:6;index:LiteLLM_DailyUserSpend_mcp_namespaced_tool_name_idx" json:"mcp_namespaced_tool_name"`
	Endpoint                           *string  `gorm:"column:endpoint;uniqueIndex:LiteLLM_DailyUserSpend_user_id_date_api_key_model_custom_ll_key,priority:7;index:LiteLLM_DailyUserSpend_endpoint_idx" json:"endpoint"`
	PromptTokens                       int64    `gorm:"column:prompt_tokens;default:0;not null" json:"prompt_tokens"`
	CompletionTokens                   int64    `gorm:"column:completion_tokens;default:0;not null" json:"completion_tokens"`
	CacheReadInputTokens               int64    `gorm:"column:cache_read_input_tokens;default:0;not null" json:"cache_read_input_tokens"`
	CacheCreationInputTokens           int64    `gorm:"column:cache_creation_input_tokens;default:0;not null" json:"cache_creation_input_tokens"`
	CompressionSavedTokens             int64    `gorm:"column:compression_saved_tokens;default:0;not null" json:"compression_saved_tokens"`
	CompressionSavingsSpend            float64  `gorm:"column:compression_savings_spend;type:double precision;default:0;not null" json:"compression_savings_spend"`
	PromptCachingSavingsSpend          float64  `gorm:"column:prompt_caching_savings_spend;type:double precision;default:0;not null" json:"prompt_caching_savings_spend"`
	GatewayInjectedCachingSavingsSpend float64  `gorm:"column:gateway_injected_caching_savings_spend;type:double precision;default:0;not null" json:"gateway_injected_caching_savings_spend"`
	AutorouterSavingsSpend             float64  `gorm:"column:autorouter_savings_spend;type:double precision;default:0;not null" json:"autorouter_savings_spend"`
	GuardrailSpend                     float64  `gorm:"column:guardrail_spend;type:double precision;default:0;not null" json:"guardrail_spend"`
	CustomerMarginSpend                float64  `gorm:"column:customer_margin_spend;type:double precision;default:0;not null" json:"customer_margin_spend"`
	Spend                              float64  `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	APIRequests                        int64    `gorm:"column:api_requests;default:0;not null" json:"api_requests"`
	SuccessfulRequests                 int64    `gorm:"column:successful_requests;default:0;not null" json:"successful_requests"`
	FailedRequests                     int64    `gorm:"column:failed_requests;default:0;not null" json:"failed_requests"`
	TotalResponseTimeMs                int64    `gorm:"column:total_response_time_ms;default:0;not null" json:"total_response_time_ms"`
	TimedRequests                      int64    `gorm:"column:timed_requests;default:0;not null" json:"timed_requests"`
	CreatedAt                          DateTime `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt                          DateTime `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMDailyUserSpend) TableName() string {
	return "LiteLLM_DailyUserSpend"
}

func (m *LiteLLMDailyUserSpend) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMDailyUserSpend) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMProviderDailyBilledSpend struct {
	Provider    string   `gorm:"column:provider;primaryKey" json:"provider"`
	Date        string   `gorm:"column:date;primaryKey" json:"date"`
	BilledSpend float64  `gorm:"column:billed_spend;type:double precision;not null" json:"billed_spend"`
	Scope       string   `gorm:"column:scope;not null" json:"scope"`
	FetchedAt   DateTime `gorm:"column:fetched_at;type:timestamp(3);default:CURRENT_TIMESTAMP;not null" json:"fetched_at"`
}

func (LiteLLMProviderDailyBilledSpend) TableName() string {
	return "LiteLLM_ProviderDailyBilledSpend"
}

func (m *LiteLLMProviderDailyBilledSpend) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.FetchedAt.IsZero() {
		m.FetchedAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMDailyGlobalSpend struct {
	ID                                 string   `gorm:"column:id;primaryKey" json:"id"`
	Date                               string   `gorm:"column:date;uniqueIndex:LiteLLM_DailyGlobalSpend_date_model_model_group_custom_llm__key,priority:1;index:LiteLLM_DailyGlobalSpend_date_idx;not null" json:"date"`
	Model                              *string  `gorm:"column:model;uniqueIndex:LiteLLM_DailyGlobalSpend_date_model_model_group_custom_llm__key,priority:2" json:"model"`
	ModelGroup                         *string  `gorm:"column:model_group;uniqueIndex:LiteLLM_DailyGlobalSpend_date_model_model_group_custom_llm__key,priority:3" json:"model_group"`
	CustomLlmProvider                  *string  `gorm:"column:custom_llm_provider;uniqueIndex:LiteLLM_DailyGlobalSpend_date_model_model_group_custom_llm__key,priority:4" json:"custom_llm_provider"`
	McpNamespacedToolName              *string  `gorm:"column:mcp_namespaced_tool_name;uniqueIndex:LiteLLM_DailyGlobalSpend_date_model_model_group_custom_llm__key,priority:5" json:"mcp_namespaced_tool_name"`
	Endpoint                           *string  `gorm:"column:endpoint;uniqueIndex:LiteLLM_DailyGlobalSpend_date_model_model_group_custom_llm__key,priority:6" json:"endpoint"`
	PromptTokens                       int64    `gorm:"column:prompt_tokens;default:0;not null" json:"prompt_tokens"`
	CompletionTokens                   int64    `gorm:"column:completion_tokens;default:0;not null" json:"completion_tokens"`
	CacheReadInputTokens               int64    `gorm:"column:cache_read_input_tokens;default:0;not null" json:"cache_read_input_tokens"`
	CacheCreationInputTokens           int64    `gorm:"column:cache_creation_input_tokens;default:0;not null" json:"cache_creation_input_tokens"`
	CompressionSavedTokens             int64    `gorm:"column:compression_saved_tokens;default:0;not null" json:"compression_saved_tokens"`
	CompressionSavingsSpend            float64  `gorm:"column:compression_savings_spend;type:double precision;default:0;not null" json:"compression_savings_spend"`
	PromptCachingSavingsSpend          float64  `gorm:"column:prompt_caching_savings_spend;type:double precision;default:0;not null" json:"prompt_caching_savings_spend"`
	GatewayInjectedCachingSavingsSpend float64  `gorm:"column:gateway_injected_caching_savings_spend;type:double precision;default:0;not null" json:"gateway_injected_caching_savings_spend"`
	AutorouterSavingsSpend             float64  `gorm:"column:autorouter_savings_spend;type:double precision;default:0;not null" json:"autorouter_savings_spend"`
	GuardrailSpend                     float64  `gorm:"column:guardrail_spend;type:double precision;default:0;not null" json:"guardrail_spend"`
	CustomerMarginSpend                float64  `gorm:"column:customer_margin_spend;type:double precision;default:0;not null" json:"customer_margin_spend"`
	Spend                              float64  `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	APIRequests                        int64    `gorm:"column:api_requests;default:0;not null" json:"api_requests"`
	SuccessfulRequests                 int64    `gorm:"column:successful_requests;default:0;not null" json:"successful_requests"`
	FailedRequests                     int64    `gorm:"column:failed_requests;default:0;not null" json:"failed_requests"`
	TotalResponseTimeMs                int64    `gorm:"column:total_response_time_ms;default:0;not null" json:"total_response_time_ms"`
	TimedRequests                      int64    `gorm:"column:timed_requests;default:0;not null" json:"timed_requests"`
	CreatedAt                          DateTime `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt                          DateTime `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMDailyGlobalSpend) TableName() string {
	return "LiteLLM_DailyGlobalSpend"
}

func (m *LiteLLMDailyGlobalSpend) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMDailyGlobalSpend) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMDailyOrganizationSpend struct {
	ID                                 string   `gorm:"column:id;primaryKey" json:"id"`
	OrganizationID                     *string  `gorm:"column:organization_id;uniqueIndex:LiteLLM_DailyOrganizationSpend_organization_id_date_api_key_key,priority:1;index:LiteLLM_DailyOrganizationSpend_organization_id_date_idx,priority:1" json:"organization_id"`
	Date                               string   `gorm:"column:date;uniqueIndex:LiteLLM_DailyOrganizationSpend_organization_id_date_api_key_key,priority:2;index:LiteLLM_DailyOrganizationSpend_date_idx;index:LiteLLM_DailyOrganizationSpend_organization_id_date_idx,priority:2;not null" json:"date"`
	APIKey                             string   `gorm:"column:api_key;uniqueIndex:LiteLLM_DailyOrganizationSpend_organization_id_date_api_key_key,priority:3;index:LiteLLM_DailyOrganizationSpend_api_key_idx;not null" json:"api_key"`
	Model                              *string  `gorm:"column:model;uniqueIndex:LiteLLM_DailyOrganizationSpend_organization_id_date_api_key_key,priority:4;index:LiteLLM_DailyOrganizationSpend_model_idx" json:"model"`
	ModelGroup                         *string  `gorm:"column:model_group" json:"model_group"`
	CustomLlmProvider                  *string  `gorm:"column:custom_llm_provider;uniqueIndex:LiteLLM_DailyOrganizationSpend_organization_id_date_api_key_key,priority:5" json:"custom_llm_provider"`
	McpNamespacedToolName              *string  `gorm:"column:mcp_namespaced_tool_name;uniqueIndex:LiteLLM_DailyOrganizationSpend_organization_id_date_api_key_key,priority:6;index:LiteLLM_DailyOrganizationSpend_mcp_namespaced_tool_name_idx" json:"mcp_namespaced_tool_name"`
	Endpoint                           *string  `gorm:"column:endpoint;uniqueIndex:LiteLLM_DailyOrganizationSpend_organization_id_date_api_key_key,priority:7;index:LiteLLM_DailyOrganizationSpend_endpoint_idx" json:"endpoint"`
	PromptTokens                       int64    `gorm:"column:prompt_tokens;default:0;not null" json:"prompt_tokens"`
	CompletionTokens                   int64    `gorm:"column:completion_tokens;default:0;not null" json:"completion_tokens"`
	CacheReadInputTokens               int64    `gorm:"column:cache_read_input_tokens;default:0;not null" json:"cache_read_input_tokens"`
	CacheCreationInputTokens           int64    `gorm:"column:cache_creation_input_tokens;default:0;not null" json:"cache_creation_input_tokens"`
	CompressionSavedTokens             int64    `gorm:"column:compression_saved_tokens;default:0;not null" json:"compression_saved_tokens"`
	CompressionSavingsSpend            float64  `gorm:"column:compression_savings_spend;type:double precision;default:0;not null" json:"compression_savings_spend"`
	PromptCachingSavingsSpend          float64  `gorm:"column:prompt_caching_savings_spend;type:double precision;default:0;not null" json:"prompt_caching_savings_spend"`
	GatewayInjectedCachingSavingsSpend float64  `gorm:"column:gateway_injected_caching_savings_spend;type:double precision;default:0;not null" json:"gateway_injected_caching_savings_spend"`
	AutorouterSavingsSpend             float64  `gorm:"column:autorouter_savings_spend;type:double precision;default:0;not null" json:"autorouter_savings_spend"`
	GuardrailSpend                     float64  `gorm:"column:guardrail_spend;type:double precision;default:0;not null" json:"guardrail_spend"`
	CustomerMarginSpend                float64  `gorm:"column:customer_margin_spend;type:double precision;default:0;not null" json:"customer_margin_spend"`
	Spend                              float64  `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	APIRequests                        int64    `gorm:"column:api_requests;default:0;not null" json:"api_requests"`
	SuccessfulRequests                 int64    `gorm:"column:successful_requests;default:0;not null" json:"successful_requests"`
	FailedRequests                     int64    `gorm:"column:failed_requests;default:0;not null" json:"failed_requests"`
	TotalResponseTimeMs                int64    `gorm:"column:total_response_time_ms;default:0;not null" json:"total_response_time_ms"`
	TimedRequests                      int64    `gorm:"column:timed_requests;default:0;not null" json:"timed_requests"`
	CreatedAt                          DateTime `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt                          DateTime `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMDailyOrganizationSpend) TableName() string {
	return "LiteLLM_DailyOrganizationSpend"
}

func (m *LiteLLMDailyOrganizationSpend) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMDailyOrganizationSpend) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMDailyCustomerMemberSpend struct {
	AppGroupID                         string   `gorm:"column:app_group_id;index:LiteLLM_DailyCustomerMemberSpend_app_group_id_customer_org__idx,priority:1;default:'';not null" json:"app_group_id"`
	AppID                              string   `gorm:"column:app_id;default:'';not null" json:"app_id"`
	ID                                 string   `gorm:"column:id;primaryKey" json:"id"`
	Date                               string   `gorm:"column:date;index:LiteLLM_DailyCustomerMemberSpend_app_group_id_customer_org__idx,priority:3;index:LiteLLM_DailyCustomerMemberSpend_date_idx;index:LiteLLM_DailyCustomerMemberSpend_customer_org_id_date_idx,priority:2;index:LiteLLM_DailyCustomerMemberSpend_customer_team_id_date_idx,priority:2;index:LiteLLM_DailyCustomerMemberSpend_customer_member_id_date_idx,priority:2;not null" json:"date"`
	CustomerOrgID                      string   `gorm:"column:customer_org_id;index:LiteLLM_DailyCustomerMemberSpend_app_group_id_customer_org__idx,priority:2;index:LiteLLM_DailyCustomerMemberSpend_customer_org_id_date_idx,priority:1;not null" json:"customer_org_id"`
	CustomerTeamID                     string   `gorm:"column:customer_team_id;index:LiteLLM_DailyCustomerMemberSpend_customer_team_id_date_idx,priority:1;default:'';not null" json:"customer_team_id"`
	CustomerMemberID                   string   `gorm:"column:customer_member_id;index:LiteLLM_DailyCustomerMemberSpend_customer_member_id_date_idx,priority:1;default:'';not null" json:"customer_member_id"`
	Model                              string   `gorm:"column:model;index:LiteLLM_DailyCustomerMemberSpend_model_idx;default:'';not null" json:"model"`
	ModelGroup                         string   `gorm:"column:model_group;default:'';not null" json:"model_group"`
	CustomLlmProvider                  string   `gorm:"column:custom_llm_provider;default:'';not null" json:"custom_llm_provider"`
	McpNamespacedToolName              string   `gorm:"column:mcp_namespaced_tool_name;default:'';not null" json:"mcp_namespaced_tool_name"`
	Endpoint                           string   `gorm:"column:endpoint;default:'';not null" json:"endpoint"`
	APIKey                             string   `gorm:"column:api_key;index:LiteLLM_DailyCustomerMemberSpend_api_key_idx;default:'';not null" json:"api_key"`
	Spend                              float64  `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	PromptTokens                       int64    `gorm:"column:prompt_tokens;default:0;not null" json:"prompt_tokens"`
	CompletionTokens                   int64    `gorm:"column:completion_tokens;default:0;not null" json:"completion_tokens"`
	CacheReadInputTokens               int64    `gorm:"column:cache_read_input_tokens;default:0;not null" json:"cache_read_input_tokens"`
	CacheCreationInputTokens           int64    `gorm:"column:cache_creation_input_tokens;default:0;not null" json:"cache_creation_input_tokens"`
	CacheCost                          float64  `gorm:"column:cache_cost;type:double precision;default:0;not null" json:"cache_cost"`
	PricedCacheTokens                  int64    `gorm:"column:priced_cache_tokens;default:0;not null" json:"priced_cache_tokens"`
	CompressionSavedTokens             int64    `gorm:"column:compression_saved_tokens;default:0;not null" json:"compression_saved_tokens"`
	CompressionSavingsSpend            float64  `gorm:"column:compression_savings_spend;type:double precision;default:0;not null" json:"compression_savings_spend"`
	PromptCachingSavingsSpend          float64  `gorm:"column:prompt_caching_savings_spend;type:double precision;default:0;not null" json:"prompt_caching_savings_spend"`
	GatewayInjectedCachingSavingsSpend float64  `gorm:"column:gateway_injected_caching_savings_spend;type:double precision;default:0;not null" json:"gateway_injected_caching_savings_spend"`
	AutorouterSavingsSpend             float64  `gorm:"column:autorouter_savings_spend;type:double precision;default:0;not null" json:"autorouter_savings_spend"`
	GuardrailSpend                     float64  `gorm:"column:guardrail_spend;type:double precision;default:0;not null" json:"guardrail_spend"`
	CustomerMarginSpend                float64  `gorm:"column:customer_margin_spend;type:double precision;default:0;not null" json:"customer_margin_spend"`
	APIRequests                        int64    `gorm:"column:api_requests;default:0;not null" json:"api_requests"`
	SuccessfulRequests                 int64    `gorm:"column:successful_requests;default:0;not null" json:"successful_requests"`
	FailedRequests                     int64    `gorm:"column:failed_requests;default:0;not null" json:"failed_requests"`
	TotalResponseTimeMs                int64    `gorm:"column:total_response_time_ms;default:0;not null" json:"total_response_time_ms"`
	TimedRequests                      int64    `gorm:"column:timed_requests;default:0;not null" json:"timed_requests"`
	CreatedAt                          DateTime `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt                          DateTime `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMDailyCustomerMemberSpend) TableName() string {
	return "LiteLLM_DailyCustomerMemberSpend"
}

func (m *LiteLLMDailyCustomerMemberSpend) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMDailyCustomerMemberSpend) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMDailyEndUserSpend struct {
	ID                                 string   `gorm:"column:id;primaryKey" json:"id"`
	EndUserID                          *string  `gorm:"column:end_user_id;uniqueIndex:LiteLLM_DailyEndUserSpend_end_user_id_date_api_key_model_cu_key,priority:1;index:LiteLLM_DailyEndUserSpend_end_user_id_date_idx,priority:1" json:"end_user_id"`
	Date                               string   `gorm:"column:date;uniqueIndex:LiteLLM_DailyEndUserSpend_end_user_id_date_api_key_model_cu_key,priority:2;index:LiteLLM_DailyEndUserSpend_date_idx;index:LiteLLM_DailyEndUserSpend_end_user_id_date_idx,priority:2;not null" json:"date"`
	APIKey                             string   `gorm:"column:api_key;uniqueIndex:LiteLLM_DailyEndUserSpend_end_user_id_date_api_key_model_cu_key,priority:3;index:LiteLLM_DailyEndUserSpend_api_key_idx;not null" json:"api_key"`
	Model                              *string  `gorm:"column:model;uniqueIndex:LiteLLM_DailyEndUserSpend_end_user_id_date_api_key_model_cu_key,priority:4;index:LiteLLM_DailyEndUserSpend_model_idx" json:"model"`
	ModelGroup                         *string  `gorm:"column:model_group" json:"model_group"`
	CustomLlmProvider                  *string  `gorm:"column:custom_llm_provider;uniqueIndex:LiteLLM_DailyEndUserSpend_end_user_id_date_api_key_model_cu_key,priority:5" json:"custom_llm_provider"`
	McpNamespacedToolName              *string  `gorm:"column:mcp_namespaced_tool_name;uniqueIndex:LiteLLM_DailyEndUserSpend_end_user_id_date_api_key_model_cu_key,priority:6;index:LiteLLM_DailyEndUserSpend_mcp_namespaced_tool_name_idx" json:"mcp_namespaced_tool_name"`
	Endpoint                           *string  `gorm:"column:endpoint;uniqueIndex:LiteLLM_DailyEndUserSpend_end_user_id_date_api_key_model_cu_key,priority:7;index:LiteLLM_DailyEndUserSpend_endpoint_idx" json:"endpoint"`
	PromptTokens                       int64    `gorm:"column:prompt_tokens;default:0;not null" json:"prompt_tokens"`
	CompletionTokens                   int64    `gorm:"column:completion_tokens;default:0;not null" json:"completion_tokens"`
	CacheReadInputTokens               int64    `gorm:"column:cache_read_input_tokens;default:0;not null" json:"cache_read_input_tokens"`
	CacheCreationInputTokens           int64    `gorm:"column:cache_creation_input_tokens;default:0;not null" json:"cache_creation_input_tokens"`
	CompressionSavedTokens             int64    `gorm:"column:compression_saved_tokens;default:0;not null" json:"compression_saved_tokens"`
	CompressionSavingsSpend            float64  `gorm:"column:compression_savings_spend;type:double precision;default:0;not null" json:"compression_savings_spend"`
	PromptCachingSavingsSpend          float64  `gorm:"column:prompt_caching_savings_spend;type:double precision;default:0;not null" json:"prompt_caching_savings_spend"`
	GatewayInjectedCachingSavingsSpend float64  `gorm:"column:gateway_injected_caching_savings_spend;type:double precision;default:0;not null" json:"gateway_injected_caching_savings_spend"`
	AutorouterSavingsSpend             float64  `gorm:"column:autorouter_savings_spend;type:double precision;default:0;not null" json:"autorouter_savings_spend"`
	GuardrailSpend                     float64  `gorm:"column:guardrail_spend;type:double precision;default:0;not null" json:"guardrail_spend"`
	CustomerMarginSpend                float64  `gorm:"column:customer_margin_spend;type:double precision;default:0;not null" json:"customer_margin_spend"`
	Spend                              float64  `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	APIRequests                        int64    `gorm:"column:api_requests;default:0;not null" json:"api_requests"`
	SuccessfulRequests                 int64    `gorm:"column:successful_requests;default:0;not null" json:"successful_requests"`
	FailedRequests                     int64    `gorm:"column:failed_requests;default:0;not null" json:"failed_requests"`
	TotalResponseTimeMs                int64    `gorm:"column:total_response_time_ms;default:0;not null" json:"total_response_time_ms"`
	TimedRequests                      int64    `gorm:"column:timed_requests;default:0;not null" json:"timed_requests"`
	CreatedAt                          DateTime `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt                          DateTime `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMDailyEndUserSpend) TableName() string {
	return "LiteLLM_DailyEndUserSpend"
}

func (m *LiteLLMDailyEndUserSpend) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMDailyEndUserSpend) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMDailyAgentSpend struct {
	ID                                 string   `gorm:"column:id;primaryKey" json:"id"`
	AgentID                            *string  `gorm:"column:agent_id;uniqueIndex:LiteLLM_DailyAgentSpend_agent_id_date_api_key_model_custom__key,priority:1;index:LiteLLM_DailyAgentSpend_agent_id_date_idx,priority:1" json:"agent_id"`
	Date                               string   `gorm:"column:date;uniqueIndex:LiteLLM_DailyAgentSpend_agent_id_date_api_key_model_custom__key,priority:2;index:LiteLLM_DailyAgentSpend_date_idx;index:LiteLLM_DailyAgentSpend_agent_id_date_idx,priority:2;not null" json:"date"`
	APIKey                             string   `gorm:"column:api_key;uniqueIndex:LiteLLM_DailyAgentSpend_agent_id_date_api_key_model_custom__key,priority:3;index:LiteLLM_DailyAgentSpend_api_key_idx;not null" json:"api_key"`
	Model                              *string  `gorm:"column:model;uniqueIndex:LiteLLM_DailyAgentSpend_agent_id_date_api_key_model_custom__key,priority:4;index:LiteLLM_DailyAgentSpend_model_idx" json:"model"`
	ModelGroup                         *string  `gorm:"column:model_group" json:"model_group"`
	CustomLlmProvider                  *string  `gorm:"column:custom_llm_provider;uniqueIndex:LiteLLM_DailyAgentSpend_agent_id_date_api_key_model_custom__key,priority:5" json:"custom_llm_provider"`
	McpNamespacedToolName              *string  `gorm:"column:mcp_namespaced_tool_name;uniqueIndex:LiteLLM_DailyAgentSpend_agent_id_date_api_key_model_custom__key,priority:6;index:LiteLLM_DailyAgentSpend_mcp_namespaced_tool_name_idx" json:"mcp_namespaced_tool_name"`
	Endpoint                           *string  `gorm:"column:endpoint;uniqueIndex:LiteLLM_DailyAgentSpend_agent_id_date_api_key_model_custom__key,priority:7;index:LiteLLM_DailyAgentSpend_endpoint_idx" json:"endpoint"`
	PromptTokens                       int64    `gorm:"column:prompt_tokens;default:0;not null" json:"prompt_tokens"`
	CompletionTokens                   int64    `gorm:"column:completion_tokens;default:0;not null" json:"completion_tokens"`
	CacheReadInputTokens               int64    `gorm:"column:cache_read_input_tokens;default:0;not null" json:"cache_read_input_tokens"`
	CacheCreationInputTokens           int64    `gorm:"column:cache_creation_input_tokens;default:0;not null" json:"cache_creation_input_tokens"`
	CompressionSavedTokens             int64    `gorm:"column:compression_saved_tokens;default:0;not null" json:"compression_saved_tokens"`
	CompressionSavingsSpend            float64  `gorm:"column:compression_savings_spend;type:double precision;default:0;not null" json:"compression_savings_spend"`
	PromptCachingSavingsSpend          float64  `gorm:"column:prompt_caching_savings_spend;type:double precision;default:0;not null" json:"prompt_caching_savings_spend"`
	GatewayInjectedCachingSavingsSpend float64  `gorm:"column:gateway_injected_caching_savings_spend;type:double precision;default:0;not null" json:"gateway_injected_caching_savings_spend"`
	AutorouterSavingsSpend             float64  `gorm:"column:autorouter_savings_spend;type:double precision;default:0;not null" json:"autorouter_savings_spend"`
	GuardrailSpend                     float64  `gorm:"column:guardrail_spend;type:double precision;default:0;not null" json:"guardrail_spend"`
	CustomerMarginSpend                float64  `gorm:"column:customer_margin_spend;type:double precision;default:0;not null" json:"customer_margin_spend"`
	Spend                              float64  `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	APIRequests                        int64    `gorm:"column:api_requests;default:0;not null" json:"api_requests"`
	SuccessfulRequests                 int64    `gorm:"column:successful_requests;default:0;not null" json:"successful_requests"`
	FailedRequests                     int64    `gorm:"column:failed_requests;default:0;not null" json:"failed_requests"`
	TotalResponseTimeMs                int64    `gorm:"column:total_response_time_ms;default:0;not null" json:"total_response_time_ms"`
	TimedRequests                      int64    `gorm:"column:timed_requests;default:0;not null" json:"timed_requests"`
	CreatedAt                          DateTime `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt                          DateTime `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMDailyAgentSpend) TableName() string {
	return "LiteLLM_DailyAgentSpend"
}

func (m *LiteLLMDailyAgentSpend) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMDailyAgentSpend) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMDailyTeamSpend struct {
	ID                                 string   `gorm:"column:id;primaryKey" json:"id"`
	TeamID                             *string  `gorm:"column:team_id;uniqueIndex:LiteLLM_DailyTeamSpend_team_id_date_api_key_model_custom_ll_key,priority:1;index:LiteLLM_DailyTeamSpend_team_id_date_idx,priority:1" json:"team_id"`
	Date                               string   `gorm:"column:date;uniqueIndex:LiteLLM_DailyTeamSpend_team_id_date_api_key_model_custom_ll_key,priority:2;index:LiteLLM_DailyTeamSpend_date_idx;index:LiteLLM_DailyTeamSpend_team_id_date_idx,priority:2;not null" json:"date"`
	APIKey                             string   `gorm:"column:api_key;uniqueIndex:LiteLLM_DailyTeamSpend_team_id_date_api_key_model_custom_ll_key,priority:3;index:LiteLLM_DailyTeamSpend_api_key_idx;not null" json:"api_key"`
	Model                              *string  `gorm:"column:model;uniqueIndex:LiteLLM_DailyTeamSpend_team_id_date_api_key_model_custom_ll_key,priority:4;index:LiteLLM_DailyTeamSpend_model_idx" json:"model"`
	ModelGroup                         *string  `gorm:"column:model_group" json:"model_group"`
	CustomLlmProvider                  *string  `gorm:"column:custom_llm_provider;uniqueIndex:LiteLLM_DailyTeamSpend_team_id_date_api_key_model_custom_ll_key,priority:5" json:"custom_llm_provider"`
	McpNamespacedToolName              *string  `gorm:"column:mcp_namespaced_tool_name;uniqueIndex:LiteLLM_DailyTeamSpend_team_id_date_api_key_model_custom_ll_key,priority:6;index:LiteLLM_DailyTeamSpend_mcp_namespaced_tool_name_idx" json:"mcp_namespaced_tool_name"`
	Endpoint                           *string  `gorm:"column:endpoint;uniqueIndex:LiteLLM_DailyTeamSpend_team_id_date_api_key_model_custom_ll_key,priority:7;index:LiteLLM_DailyTeamSpend_endpoint_idx" json:"endpoint"`
	PromptTokens                       int64    `gorm:"column:prompt_tokens;default:0;not null" json:"prompt_tokens"`
	CompletionTokens                   int64    `gorm:"column:completion_tokens;default:0;not null" json:"completion_tokens"`
	CacheReadInputTokens               int64    `gorm:"column:cache_read_input_tokens;default:0;not null" json:"cache_read_input_tokens"`
	CacheCreationInputTokens           int64    `gorm:"column:cache_creation_input_tokens;default:0;not null" json:"cache_creation_input_tokens"`
	CompressionSavedTokens             int64    `gorm:"column:compression_saved_tokens;default:0;not null" json:"compression_saved_tokens"`
	CompressionSavingsSpend            float64  `gorm:"column:compression_savings_spend;type:double precision;default:0;not null" json:"compression_savings_spend"`
	PromptCachingSavingsSpend          float64  `gorm:"column:prompt_caching_savings_spend;type:double precision;default:0;not null" json:"prompt_caching_savings_spend"`
	GatewayInjectedCachingSavingsSpend float64  `gorm:"column:gateway_injected_caching_savings_spend;type:double precision;default:0;not null" json:"gateway_injected_caching_savings_spend"`
	AutorouterSavingsSpend             float64  `gorm:"column:autorouter_savings_spend;type:double precision;default:0;not null" json:"autorouter_savings_spend"`
	GuardrailSpend                     float64  `gorm:"column:guardrail_spend;type:double precision;default:0;not null" json:"guardrail_spend"`
	CustomerMarginSpend                float64  `gorm:"column:customer_margin_spend;type:double precision;default:0;not null" json:"customer_margin_spend"`
	Spend                              float64  `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	APIRequests                        int64    `gorm:"column:api_requests;default:0;not null" json:"api_requests"`
	SuccessfulRequests                 int64    `gorm:"column:successful_requests;default:0;not null" json:"successful_requests"`
	FailedRequests                     int64    `gorm:"column:failed_requests;default:0;not null" json:"failed_requests"`
	TotalResponseTimeMs                int64    `gorm:"column:total_response_time_ms;default:0;not null" json:"total_response_time_ms"`
	TimedRequests                      int64    `gorm:"column:timed_requests;default:0;not null" json:"timed_requests"`
	PtuFlatCost                        float64  `gorm:"column:ptu_flat_cost;type:double precision;default:0;not null" json:"ptu_flat_cost"`
	CreatedAt                          DateTime `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt                          DateTime `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMDailyTeamSpend) TableName() string {
	return "LiteLLM_DailyTeamSpend"
}

func (m *LiteLLMDailyTeamSpend) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMDailyTeamSpend) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMDailyTagSpend struct {
	ID                                 string   `gorm:"column:id;primaryKey" json:"id"`
	RequestID                          *string  `gorm:"column:request_id" json:"request_id"`
	Tag                                *string  `gorm:"column:tag;uniqueIndex:LiteLLM_DailyTagSpend_tag_date_api_key_model_custom_llm_pro_key,priority:1;index:LiteLLM_DailyTagSpend_tag_date_idx,priority:1" json:"tag"`
	Date                               string   `gorm:"column:date;uniqueIndex:LiteLLM_DailyTagSpend_tag_date_api_key_model_custom_llm_pro_key,priority:2;index:LiteLLM_DailyTagSpend_date_idx;index:LiteLLM_DailyTagSpend_tag_date_idx,priority:2;not null" json:"date"`
	APIKey                             string   `gorm:"column:api_key;uniqueIndex:LiteLLM_DailyTagSpend_tag_date_api_key_model_custom_llm_pro_key,priority:3;index:LiteLLM_DailyTagSpend_api_key_idx;not null" json:"api_key"`
	Model                              *string  `gorm:"column:model;uniqueIndex:LiteLLM_DailyTagSpend_tag_date_api_key_model_custom_llm_pro_key,priority:4;index:LiteLLM_DailyTagSpend_model_idx" json:"model"`
	ModelGroup                         *string  `gorm:"column:model_group" json:"model_group"`
	CustomLlmProvider                  *string  `gorm:"column:custom_llm_provider;uniqueIndex:LiteLLM_DailyTagSpend_tag_date_api_key_model_custom_llm_pro_key,priority:5" json:"custom_llm_provider"`
	McpNamespacedToolName              *string  `gorm:"column:mcp_namespaced_tool_name;uniqueIndex:LiteLLM_DailyTagSpend_tag_date_api_key_model_custom_llm_pro_key,priority:6;index:LiteLLM_DailyTagSpend_mcp_namespaced_tool_name_idx" json:"mcp_namespaced_tool_name"`
	Endpoint                           *string  `gorm:"column:endpoint;uniqueIndex:LiteLLM_DailyTagSpend_tag_date_api_key_model_custom_llm_pro_key,priority:7;index:LiteLLM_DailyTagSpend_endpoint_idx" json:"endpoint"`
	PromptTokens                       int64    `gorm:"column:prompt_tokens;default:0;not null" json:"prompt_tokens"`
	CompletionTokens                   int64    `gorm:"column:completion_tokens;default:0;not null" json:"completion_tokens"`
	CacheReadInputTokens               int64    `gorm:"column:cache_read_input_tokens;default:0;not null" json:"cache_read_input_tokens"`
	CacheCreationInputTokens           int64    `gorm:"column:cache_creation_input_tokens;default:0;not null" json:"cache_creation_input_tokens"`
	CompressionSavedTokens             int64    `gorm:"column:compression_saved_tokens;default:0;not null" json:"compression_saved_tokens"`
	CompressionSavingsSpend            float64  `gorm:"column:compression_savings_spend;type:double precision;default:0;not null" json:"compression_savings_spend"`
	PromptCachingSavingsSpend          float64  `gorm:"column:prompt_caching_savings_spend;type:double precision;default:0;not null" json:"prompt_caching_savings_spend"`
	GatewayInjectedCachingSavingsSpend float64  `gorm:"column:gateway_injected_caching_savings_spend;type:double precision;default:0;not null" json:"gateway_injected_caching_savings_spend"`
	AutorouterSavingsSpend             float64  `gorm:"column:autorouter_savings_spend;type:double precision;default:0;not null" json:"autorouter_savings_spend"`
	GuardrailSpend                     float64  `gorm:"column:guardrail_spend;type:double precision;default:0;not null" json:"guardrail_spend"`
	CustomerMarginSpend                float64  `gorm:"column:customer_margin_spend;type:double precision;default:0;not null" json:"customer_margin_spend"`
	Spend                              float64  `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	APIRequests                        int64    `gorm:"column:api_requests;default:0;not null" json:"api_requests"`
	SuccessfulRequests                 int64    `gorm:"column:successful_requests;default:0;not null" json:"successful_requests"`
	FailedRequests                     int64    `gorm:"column:failed_requests;default:0;not null" json:"failed_requests"`
	TotalResponseTimeMs                int64    `gorm:"column:total_response_time_ms;default:0;not null" json:"total_response_time_ms"`
	TimedRequests                      int64    `gorm:"column:timed_requests;default:0;not null" json:"timed_requests"`
	CreatedAt                          DateTime `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt                          DateTime `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMDailyTagSpend) TableName() string {
	return "LiteLLM_DailyTagSpend"
}

func (m *LiteLLMDailyTagSpend) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMDailyTagSpend) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMProxyWorkerHeartbeat struct {
	WorkerID                   string    `gorm:"column:worker_id;primaryKey" json:"worker_id"`
	Hostname                   string    `gorm:"column:hostname;not null" json:"hostname"`
	StartedAt                  DateTime  `gorm:"column:started_at;type:timestamp(3);default:CURRENT_TIMESTAMP;not null" json:"started_at"`
	LastHeartbeatAt            DateTime  `gorm:"column:last_heartbeat_at;type:timestamp(3);default:CURRENT_TIMESTAMP;not null" json:"last_heartbeat_at"`
	NewestMigration            *string   `gorm:"column:newest_migration" json:"newest_migration"`
	NewestMigrationStableSince *DateTime `gorm:"column:newest_migration_stable_since;type:timestamp(3)" json:"newest_migration_stable_since"`
}

func (LiteLLMProxyWorkerHeartbeat) TableName() string {
	return "LiteLLM_ProxyWorkerHeartbeat"
}

func (m *LiteLLMProxyWorkerHeartbeat) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.StartedAt.IsZero() {
		m.StartedAt = DateTime{Time: now}
	}
	if m.LastHeartbeatAt.IsZero() {
		m.LastHeartbeatAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMDestructiveMigration struct {
	MigrationName string   `gorm:"column:migration_name;primaryKey" json:"migration_name"`
	AppliedAt     DateTime `gorm:"column:applied_at;type:timestamp(3);default:CURRENT_TIMESTAMP;not null" json:"applied_at"`
}

func (LiteLLMDestructiveMigration) TableName() string {
	return "LiteLLM_DestructiveMigration"
}

func (m *LiteLLMDestructiveMigration) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.AppliedAt.IsZero() {
		m.AppliedAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMCronJob struct {
	CronjobID   string   `gorm:"column:cronjob_id;primaryKey" json:"cronjob_id"`
	PodID       string   `gorm:"column:pod_id;not null" json:"pod_id"`
	Status      string   `gorm:"column:status;default:'INACTIVE';not null" json:"status"`
	LastUpdated DateTime `gorm:"column:last_updated;type:timestamp(3);default:CURRENT_TIMESTAMP;not null" json:"last_updated"`
	TTL         DateTime `gorm:"column:ttl;type:timestamp(3);not null" json:"ttl"`
}

func (LiteLLMCronJob) TableName() string {
	return "LiteLLM_CronJob"
}

func (m *LiteLLMCronJob) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CronjobID == "" {
		m.CronjobID = cuid.New()
	}
	if m.LastUpdated.IsZero() {
		m.LastUpdated = DateTime{Time: now}
	}
	return nil
}

type LiteLLMScheduledJobRun struct {
	ID             string    `gorm:"column:id;primaryKey" json:"id"`
	JobName        string    `gorm:"column:job_name;index:LiteLLM_ScheduledJobRun_job_name_status_idx,priority:1;not null" json:"job_name"`
	LockGroup      string    `gorm:"column:lock_group;index:LiteLLM_ScheduledJobRun_lock_group_status_idx,priority:1;not null" json:"lock_group"`
	Schedule       string    `gorm:"column:schedule;not null" json:"schedule"`
	ScheduledFor   DateTime  `gorm:"column:scheduled_for;type:timestamptz(3);not null" json:"scheduled_for"`
	Status         string    `gorm:"column:status;index:LiteLLM_ScheduledJobRun_job_name_status_idx,priority:2;index:LiteLLM_ScheduledJobRun_lock_group_status_idx,priority:2;default:'PENDING';not null" json:"status"`
	ClaimedBy      *string   `gorm:"column:claimed_by" json:"claimed_by"`
	ClaimedAt      *DateTime `gorm:"column:claimed_at;type:timestamptz(3)" json:"claimed_at"`
	LeaseExpiresAt *DateTime `gorm:"column:lease_expires_at;type:timestamptz(3)" json:"lease_expires_at"`
	FinishedAt     *DateTime `gorm:"column:finished_at;type:timestamptz(3)" json:"finished_at"`
	CreatedAt      DateTime  `gorm:"column:created_at;type:timestamptz(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
}

func (LiteLLMScheduledJobRun) TableName() string {
	return "LiteLLM_ScheduledJobRun"
}

func (m *LiteLLMScheduledJobRun) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMManagedFileTable struct {
	ID               string             `gorm:"column:id;primaryKey" json:"id"`
	UnifiedFileID    string             `gorm:"column:unified_file_id;uniqueIndex:LiteLLM_ManagedFileTable_unified_file_id_key;index:LiteLLM_ManagedFileTable_unified_file_id_idx;not null" json:"unified_file_id"`
	FileObject       datatypes.JSON     `gorm:"column:file_object" json:"file_object"`
	ModelMappings    datatypes.JSON     `gorm:"column:model_mappings;not null" json:"model_mappings"`
	FlatModelFileIds ScalarList[string] `gorm:"column:flat_model_file_ids;index:LiteLLM_ManagedFileTable_flat_model_file_ids_idx,type:gin;type:text[]" json:"flat_model_file_ids"`
	StorageBackend   *string            `gorm:"column:storage_backend" json:"storage_backend"`
	StorageURL       *string            `gorm:"column:storage_url" json:"storage_url"`
	CreatedAt        DateTime           `gorm:"column:created_at;index:LiteLLM_ManagedFileTable_team_id_created_at_idx,priority:2,sort:desc;index:LiteLLM_ManagedFileTable_created_by_created_at_idx,priority:2,sort:desc;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy        *string            `gorm:"column:created_by;index:LiteLLM_ManagedFileTable_created_by_created_at_idx,priority:1" json:"created_by"`
	TeamID           *string            `gorm:"column:team_id;index:LiteLLM_ManagedFileTable_team_id_created_at_idx,priority:1" json:"team_id"`
	UpdatedAt        DateTime           `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy        *string            `gorm:"column:updated_by" json:"updated_by"`
}

func (LiteLLMManagedFileTable) TableName() string {
	return "LiteLLM_ManagedFileTable"
}

func (m *LiteLLMManagedFileTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMManagedFileTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMManagedObjectTable struct {
	ID                    string         `gorm:"column:id;primaryKey" json:"id"`
	UnifiedObjectID       string         `gorm:"column:unified_object_id;uniqueIndex:LiteLLM_ManagedObjectTable_unified_object_id_key;index:LiteLLM_ManagedObjectTable_unified_object_id_idx;not null" json:"unified_object_id"`
	ModelObjectID         string         `gorm:"column:model_object_id;uniqueIndex:LiteLLM_ManagedObjectTable_model_object_id_key;index:LiteLLM_ManagedObjectTable_model_object_id_idx;not null" json:"model_object_id"`
	FileObject            datatypes.JSON `gorm:"column:file_object;not null" json:"file_object"`
	FilePurpose           string         `gorm:"column:file_purpose;not null" json:"file_purpose"`
	Status                *string        `gorm:"column:status" json:"status"`
	BatchProcessed        bool           `gorm:"column:batch_processed;default:false;not null" json:"batch_processed"`
	CreatedAt             DateTime       `gorm:"column:created_at;index:LiteLLM_ManagedObjectTable_team_id_created_at_idx,priority:2,sort:desc;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy             *string        `gorm:"column:created_by" json:"created_by"`
	TeamID                *string        `gorm:"column:team_id;index:LiteLLM_ManagedObjectTable_team_id_created_at_idx,priority:1" json:"team_id"`
	OrgID                 *string        `gorm:"column:org_id" json:"org_id"`
	APIKey                *string        `gorm:"column:api_key" json:"api_key"`
	RequestTags           datatypes.JSON `gorm:"column:request_tags;default:'[]'" json:"request_tags"`
	EndUserID             *string        `gorm:"column:end_user_id" json:"end_user_id"`
	CreatorBillingContext datatypes.JSON `gorm:"column:creator_billing_context" json:"creator_billing_context"`
	UpdatedAt             DateTime       `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy             *string        `gorm:"column:updated_by" json:"updated_by"`
}

func (LiteLLMManagedObjectTable) TableName() string {
	return "LiteLLM_ManagedObjectTable"
}

func (m *LiteLLMManagedObjectTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMManagedObjectTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMManagedFileContentTable struct {
	ID        string   `gorm:"column:id;primaryKey" json:"id"`
	Content   []byte   `gorm:"column:content;not null" json:"content"`
	CreatedAt DateTime `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
}

func (LiteLLMManagedFileContentTable) TableName() string {
	return "LiteLLM_ManagedFileContentTable"
}

func (m *LiteLLMManagedFileContentTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMManagedVectorStoreTable struct {
	ID                   string             `gorm:"column:id;primaryKey" json:"id"`
	UnifiedResourceID    string             `gorm:"column:unified_resource_id;uniqueIndex:LiteLLM_ManagedVectorStoreTable_unified_resource_id_key;index:LiteLLM_ManagedVectorStoreTable_unified_resource_id_idx;not null" json:"unified_resource_id"`
	ResourceObject       datatypes.JSON     `gorm:"column:resource_object" json:"resource_object"`
	ModelMappings        datatypes.JSON     `gorm:"column:model_mappings;not null" json:"model_mappings"`
	FlatModelResourceIds ScalarList[string] `gorm:"column:flat_model_resource_ids;type:text[]" json:"flat_model_resource_ids"`
	StorageBackend       *string            `gorm:"column:storage_backend" json:"storage_backend"`
	StorageURL           *string            `gorm:"column:storage_url" json:"storage_url"`
	CreatedAt            DateTime           `gorm:"column:created_at;index:LiteLLM_ManagedVectorStoreTable_team_id_created_at_idx,priority:2,sort:desc;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy            *string            `gorm:"column:created_by" json:"created_by"`
	TeamID               *string            `gorm:"column:team_id;index:LiteLLM_ManagedVectorStoreTable_team_id_created_at_idx,priority:1" json:"team_id"`
	UpdatedAt            DateTime           `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy            *string            `gorm:"column:updated_by" json:"updated_by"`
}

func (LiteLLMManagedVectorStoreTable) TableName() string {
	return "LiteLLM_ManagedVectorStoreTable"
}

func (m *LiteLLMManagedVectorStoreTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMManagedVectorStoreTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMManagedVectorStoresTable struct {
	VectorStoreID          string         `gorm:"column:vector_store_id;primaryKey" json:"vector_store_id"`
	CustomLlmProvider      string         `gorm:"column:custom_llm_provider;not null" json:"custom_llm_provider"`
	VectorStoreName        *string        `gorm:"column:vector_store_name" json:"vector_store_name"`
	VectorStoreDescription *string        `gorm:"column:vector_store_description" json:"vector_store_description"`
	VectorStoreMetadata    datatypes.JSON `gorm:"column:vector_store_metadata" json:"vector_store_metadata"`
	CreatedAt              DateTime       `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt              DateTime       `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
	LitellmCredentialName  *string        `gorm:"column:litellm_credential_name" json:"litellm_credential_name"`
	LitellmParams          datatypes.JSON `gorm:"column:litellm_params" json:"litellm_params"`
	TeamID                 *string        `gorm:"column:team_id;index:LiteLLM_ManagedVectorStoresTable_team_id_idx" json:"team_id"`
	UserID                 *string        `gorm:"column:user_id;index:LiteLLM_ManagedVectorStoresTable_user_id_idx" json:"user_id"`
}

func (LiteLLMManagedVectorStoresTable) TableName() string {
	return "LiteLLM_ManagedVectorStoresTable"
}

func (m *LiteLLMManagedVectorStoresTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMManagedVectorStoresTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMGuardrailsTable struct {
	GuardrailID           string         `gorm:"column:guardrail_id;primaryKey" json:"guardrail_id"`
	GuardrailName         string         `gorm:"column:guardrail_name;uniqueIndex:LiteLLM_GuardrailsTable_guardrail_name_key;not null" json:"guardrail_name"`
	ActivatedMountedClass *string        `gorm:"column:activated_mounted_class" json:"activated_mounted_class"`
	LitellmParams         datatypes.JSON `gorm:"column:litellm_params;not null" json:"litellm_params"`
	GuardrailInfo         datatypes.JSON `gorm:"column:guardrail_info" json:"guardrail_info"`
	TeamID                *string        `gorm:"column:team_id" json:"team_id"`
	CreatedAt             DateTime       `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt             DateTime       `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
	Status                *string        `gorm:"column:status;index:LiteLLM_GuardrailsTable_status_idx;default:'active';not null" json:"status"`
	SubmittedAt           *DateTime      `gorm:"column:submitted_at;type:timestamp(3)" json:"submitted_at"`
	ReviewedAt            *DateTime      `gorm:"column:reviewed_at;type:timestamp(3)" json:"reviewed_at"`
}

func (LiteLLMGuardrailsTable) TableName() string {
	return "LiteLLM_GuardrailsTable"
}

func (m *LiteLLMGuardrailsTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.GuardrailID == "" {
		m.GuardrailID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMGuardrailsTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMDailyGuardrailMetrics struct {
	GuardrailID       string   `gorm:"column:guardrail_id;primaryKey;index:LiteLLM_DailyGuardrailMetrics_guardrail_id_idx" json:"guardrail_id"`
	Date              string   `gorm:"column:date;primaryKey;index:LiteLLM_DailyGuardrailMetrics_date_idx" json:"date"`
	RequestsEvaluated int64    `gorm:"column:requests_evaluated;default:0;not null" json:"requests_evaluated"`
	PassedCount       int64    `gorm:"column:passed_count;default:0;not null" json:"passed_count"`
	BlockedCount      int64    `gorm:"column:blocked_count;default:0;not null" json:"blocked_count"`
	FlaggedCount      int64    `gorm:"column:flagged_count;default:0;not null" json:"flagged_count"`
	AvgScore          *float64 `gorm:"column:avg_score;type:double precision" json:"avg_score"`
	AvgLatencyMs      *float64 `gorm:"column:avg_latency_ms;type:double precision" json:"avg_latency_ms"`
	TotalLatencyMs    float64  `gorm:"column:total_latency_ms;type:double precision;default:0;not null" json:"total_latency_ms"`
	LatencyCount      int64    `gorm:"column:latency_count;default:0;not null" json:"latency_count"`
	CreatedAt         DateTime `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt         DateTime `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMDailyGuardrailMetrics) TableName() string {
	return "LiteLLM_DailyGuardrailMetrics"
}

func (m *LiteLLMDailyGuardrailMetrics) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMDailyGuardrailMetrics) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMDailyGuardrailUsageUnits struct {
	GuardrailID    string   `gorm:"column:guardrail_id;primaryKey" json:"guardrail_id"`
	Date           string   `gorm:"column:date;primaryKey;index:LiteLLM_DailyGuardrailUsageUnits_date_idx" json:"date"`
	TeamID         string   `gorm:"column:team_id;primaryKey" json:"team_id"`
	APIKey         string   `gorm:"column:api_key;primaryKey" json:"api_key"`
	UsageUnit      string   `gorm:"column:usage_unit;primaryKey" json:"usage_unit"`
	Units          int64    `gorm:"column:units;default:0;not null" json:"units"`
	Cost           *float64 `gorm:"column:cost;type:double precision" json:"cost"`
	UntrackedUnits int64    `gorm:"column:untracked_units;default:0;not null" json:"untracked_units"`
	CreatedAt      DateTime `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt      DateTime `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMDailyGuardrailUsageUnits) TableName() string {
	return "LiteLLM_DailyGuardrailUsageUnits"
}

func (m *LiteLLMDailyGuardrailUsageUnits) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMDailyGuardrailUsageUnits) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMDailyPolicyMetrics struct {
	PolicyID          string   `gorm:"column:policy_id;primaryKey;index:LiteLLM_DailyPolicyMetrics_policy_id_idx" json:"policy_id"`
	Date              string   `gorm:"column:date;primaryKey;index:LiteLLM_DailyPolicyMetrics_date_idx" json:"date"`
	RequestsEvaluated int64    `gorm:"column:requests_evaluated;default:0;not null" json:"requests_evaluated"`
	PassedCount       int64    `gorm:"column:passed_count;default:0;not null" json:"passed_count"`
	BlockedCount      int64    `gorm:"column:blocked_count;default:0;not null" json:"blocked_count"`
	FlaggedCount      int64    `gorm:"column:flagged_count;default:0;not null" json:"flagged_count"`
	AvgScore          *float64 `gorm:"column:avg_score;type:double precision" json:"avg_score"`
	AvgLatencyMs      *float64 `gorm:"column:avg_latency_ms;type:double precision" json:"avg_latency_ms"`
	CreatedAt         DateTime `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt         DateTime `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMDailyPolicyMetrics) TableName() string {
	return "LiteLLM_DailyPolicyMetrics"
}

func (m *LiteLLMDailyPolicyMetrics) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMDailyPolicyMetrics) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMSpendLogGuardrailIndex struct {
	RequestID   string   `gorm:"column:request_id;primaryKey" json:"request_id"`
	GuardrailID string   `gorm:"column:guardrail_id;primaryKey;index:LiteLLM_SpendLogGuardrailIndex_guardrail_id_start_time_idx,priority:1" json:"guardrail_id"`
	PolicyID    *string  `gorm:"column:policy_id;index:LiteLLM_SpendLogGuardrailIndex_policy_id_start_time_idx,priority:1" json:"policy_id"`
	StartTime   DateTime `gorm:"column:start_time;index:LiteLLM_SpendLogGuardrailIndex_guardrail_id_start_time_idx,priority:2;index:LiteLLM_SpendLogGuardrailIndex_policy_id_start_time_idx,priority:2;type:timestamp(3);not null" json:"start_time"`
}

func (LiteLLMSpendLogGuardrailIndex) TableName() string {
	return "LiteLLM_SpendLogGuardrailIndex"
}

type LiteLLMSpendLogToolIndex struct {
	RequestID string   `gorm:"column:request_id;primaryKey" json:"request_id"`
	ToolName  string   `gorm:"column:tool_name;primaryKey;index:LiteLLM_SpendLogToolIndex_tool_name_start_time_idx,priority:1" json:"tool_name"`
	StartTime DateTime `gorm:"column:start_time;index:LiteLLM_SpendLogToolIndex_tool_name_start_time_idx,priority:2;index:LiteLLM_SpendLogToolIndex_start_time_idx;type:timestamp(3);not null" json:"start_time"`
}

func (LiteLLMSpendLogToolIndex) TableName() string {
	return "LiteLLM_SpendLogToolIndex"
}

type LiteLLMDailyToolSpend struct {
	Date         string   `gorm:"column:date;primaryKey" json:"date"`
	ToolName     string   `gorm:"column:tool_name;primaryKey" json:"tool_name"`
	Spend        float64  `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	TotalTokens  int64    `gorm:"column:total_tokens;default:0;not null" json:"total_tokens"`
	RequestCount int64    `gorm:"column:request_count;default:0;not null" json:"request_count"`
	CreatedAt    DateTime `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt    DateTime `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMDailyToolSpend) TableName() string {
	return "LiteLLM_DailyToolSpend"
}

func (m *LiteLLMDailyToolSpend) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMDailyToolSpend) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMDailyModelUsage struct {
	Date                string   `gorm:"column:date;primaryKey;index:LiteLLM_DailyModelUsage_date_idx" json:"date"`
	ModelGroup          string   `gorm:"column:model_group;primaryKey;index:LiteLLM_DailyModelUsage_model_group_idx" json:"model_group"`
	Model               string   `gorm:"column:model;primaryKey" json:"model"`
	CustomLlmProvider   string   `gorm:"column:custom_llm_provider;primaryKey" json:"custom_llm_provider"`
	TaskType            string   `gorm:"column:task_type;primaryKey" json:"task_type"`
	Spend               float64  `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	PromptTokens        int64    `gorm:"column:prompt_tokens;default:0;not null" json:"prompt_tokens"`
	CompletionTokens    int64    `gorm:"column:completion_tokens;default:0;not null" json:"completion_tokens"`
	RequestCount        int64    `gorm:"column:request_count;default:0;not null" json:"request_count"`
	SuccessfulRequests  int64    `gorm:"column:successful_requests;default:0;not null" json:"successful_requests"`
	FailedRequests      int64    `gorm:"column:failed_requests;default:0;not null" json:"failed_requests"`
	TotalResponseTimeMs int64    `gorm:"column:total_response_time_ms;default:0;not null" json:"total_response_time_ms"`
	TimedRequests       int64    `gorm:"column:timed_requests;default:0;not null" json:"timed_requests"`
	CreatedAt           DateTime `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt           DateTime `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMDailyModelUsage) TableName() string {
	return "LiteLLM_DailyModelUsage"
}

func (m *LiteLLMDailyModelUsage) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMDailyModelUsage) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMDailyGatewayRequests struct {
	Date               string   `gorm:"column:date;primaryKey;index:LiteLLM_DailyGatewayRequests_date_idx" json:"date"`
	Category           string   `gorm:"column:category;primaryKey" json:"category"`
	Route              string   `gorm:"column:route;primaryKey" json:"route"`
	SuccessfulRequests int64    `gorm:"column:successful_requests;default:0;not null" json:"successful_requests"`
	FailedRequests     int64    `gorm:"column:failed_requests;default:0;not null" json:"failed_requests"`
	CreatedAt          DateTime `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt          DateTime `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMDailyGatewayRequests) TableName() string {
	return "LiteLLM_DailyGatewayRequests"
}

func (m *LiteLLMDailyGatewayRequests) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMDailyGatewayRequests) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMDailyGatewayFailedRequests struct {
	Date           string   `gorm:"column:date;primaryKey;index:LiteLLM_DailyGatewayFailedRequests_date_idx" json:"date"`
	Category       string   `gorm:"column:category;primaryKey" json:"category"`
	Route          string   `gorm:"column:route;primaryKey" json:"route"`
	StatusCode     int      `gorm:"column:status_code;primaryKey;size:32" json:"status_code"`
	FailedRequests int64    `gorm:"column:failed_requests;default:0;not null" json:"failed_requests"`
	CreatedAt      DateTime `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt      DateTime `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMDailyGatewayFailedRequests) TableName() string {
	return "LiteLLM_DailyGatewayFailedRequests"
}

func (m *LiteLLMDailyGatewayFailedRequests) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMDailyGatewayFailedRequests) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMDailyRequestErrors struct {
	Date           string   `gorm:"column:date;primaryKey;index:LiteLLM_DailyRequestErrors_date_idx" json:"date"`
	APIKey         string   `gorm:"column:api_key;primaryKey" json:"api_key"`
	TeamID         string   `gorm:"column:team_id;primaryKey;default:''" json:"team_id"`
	UserID         string   `gorm:"column:user_id;primaryKey;default:''" json:"user_id"`
	ModelGroup     string   `gorm:"column:model_group;primaryKey;default:''" json:"model_group"`
	StatusCode     int      `gorm:"column:status_code;primaryKey;size:32" json:"status_code"`
	FailedRequests int64    `gorm:"column:failed_requests;default:0;not null" json:"failed_requests"`
	CreatedAt      DateTime `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt      DateTime `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMDailyRequestErrors) TableName() string {
	return "LiteLLM_DailyRequestErrors"
}

func (m *LiteLLMDailyRequestErrors) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMDailyRequestErrors) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMPromptTable struct {
	ID            string         `gorm:"column:id;primaryKey" json:"id"`
	PromptID      string         `gorm:"column:prompt_id;uniqueIndex:LiteLLM_PromptTable_prompt_id_version_environment_key,priority:1;index:LiteLLM_PromptTable_prompt_id_environment_idx,priority:1;index:LiteLLM_PromptTable_prompt_id_idx;not null" json:"prompt_id"`
	Version       *int           `gorm:"column:version;uniqueIndex:LiteLLM_PromptTable_prompt_id_version_environment_key,priority:2;size:32;default:1;not null" json:"version"`
	Environment   *string        `gorm:"column:environment;uniqueIndex:LiteLLM_PromptTable_prompt_id_version_environment_key,priority:3;index:LiteLLM_PromptTable_prompt_id_environment_idx,priority:2;default:'development';not null" json:"environment"`
	CreatedBy     *string        `gorm:"column:created_by" json:"created_by"`
	LitellmParams datatypes.JSON `gorm:"column:litellm_params;not null" json:"litellm_params"`
	PromptInfo    datatypes.JSON `gorm:"column:prompt_info" json:"prompt_info"`
	CreatedAt     DateTime       `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt     DateTime       `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMPromptTable) TableName() string {
	return "LiteLLM_PromptTable"
}

func (m *LiteLLMPromptTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMPromptTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMHealthCheckTable struct {
	HealthCheckID  string         `gorm:"column:health_check_id;primaryKey" json:"health_check_id"`
	ModelName      string         `gorm:"column:model_name;index:LiteLLM_HealthCheckTable_model_name_idx;index:LiteLLM_HealthCheckTable_model_id_model_name_checked_at_idx,priority:2;not null" json:"model_name"`
	ModelID        *string        `gorm:"column:model_id;index:LiteLLM_HealthCheckTable_model_id_model_name_checked_at_idx,priority:1" json:"model_id"`
	Status         string         `gorm:"column:status;index:LiteLLM_HealthCheckTable_status_idx;not null" json:"status"`
	HealthyCount   int            `gorm:"column:healthy_count;size:32;default:0;not null" json:"healthy_count"`
	UnhealthyCount int            `gorm:"column:unhealthy_count;size:32;default:0;not null" json:"unhealthy_count"`
	ErrorMessage   *string        `gorm:"column:error_message" json:"error_message"`
	ResponseTimeMs *float64       `gorm:"column:response_time_ms;type:double precision" json:"response_time_ms"`
	Details        datatypes.JSON `gorm:"column:details" json:"details"`
	CheckedBy      *string        `gorm:"column:checked_by" json:"checked_by"`
	CheckedAt      DateTime       `gorm:"column:checked_at;index:LiteLLM_HealthCheckTable_checked_at_idx;index:LiteLLM_HealthCheckTable_model_id_model_name_checked_at_idx,priority:3,sort:desc;type:timestamp(3);default:CURRENT_TIMESTAMP;not null" json:"checked_at"`
	CreatedAt      DateTime       `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt      DateTime       `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMHealthCheckTable) TableName() string {
	return "LiteLLM_HealthCheckTable"
}

func (m *LiteLLMHealthCheckTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.HealthCheckID == "" {
		m.HealthCheckID = uuid.NewString()
	}
	if m.CheckedAt.IsZero() {
		m.CheckedAt = DateTime{Time: now}
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMHealthCheckTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMSearchToolsTable struct {
	SearchToolID   string         `gorm:"column:search_tool_id;primaryKey" json:"search_tool_id"`
	SearchToolName string         `gorm:"column:search_tool_name;uniqueIndex:LiteLLM_SearchToolsTable_search_tool_name_key;not null" json:"search_tool_name"`
	LitellmParams  datatypes.JSON `gorm:"column:litellm_params;not null" json:"litellm_params"`
	SearchToolInfo datatypes.JSON `gorm:"column:search_tool_info" json:"search_tool_info"`
	CreatedAt      DateTime       `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt      DateTime       `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMSearchToolsTable) TableName() string {
	return "LiteLLM_SearchToolsTable"
}

func (m *LiteLLMSearchToolsTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.SearchToolID == "" {
		m.SearchToolID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMSearchToolsTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMSSOConfig struct {
	ID          string         `gorm:"column:id;primaryKey" json:"id"`
	SsoSettings datatypes.JSON `gorm:"column:sso_settings;not null" json:"sso_settings"`
	CreatedAt   DateTime       `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt   DateTime       `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMSSOConfig) TableName() string {
	return "LiteLLM_SSOConfig"
}

func (m *LiteLLMSSOConfig) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMSSOConfig) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMManagedVectorStoreIndexTable struct {
	ID            string         `gorm:"column:id;primaryKey" json:"id"`
	IndexName     string         `gorm:"column:index_name;uniqueIndex:LiteLLM_ManagedVectorStoreIndexTable_index_name_key;not null" json:"index_name"`
	LitellmParams datatypes.JSON `gorm:"column:litellm_params;not null" json:"litellm_params"`
	IndexInfo     datatypes.JSON `gorm:"column:index_info" json:"index_info"`
	CreatedAt     DateTime       `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy     *string        `gorm:"column:created_by" json:"created_by"`
	UpdatedAt     DateTime       `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy     *string        `gorm:"column:updated_by" json:"updated_by"`
}

func (LiteLLMManagedVectorStoreIndexTable) TableName() string {
	return "LiteLLM_ManagedVectorStoreIndexTable"
}

func (m *LiteLLMManagedVectorStoreIndexTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMManagedVectorStoreIndexTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMCacheConfig struct {
	ID            string         `gorm:"column:id;primaryKey" json:"id"`
	CacheSettings datatypes.JSON `gorm:"column:cache_settings;not null" json:"cache_settings"`
	CreatedAt     DateTime       `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt     DateTime       `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMCacheConfig) TableName() string {
	return "LiteLLM_CacheConfig"
}

func (m *LiteLLMCacheConfig) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMCacheConfig) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMUISettings struct {
	ID         string         `gorm:"column:id;primaryKey" json:"id"`
	UISettings datatypes.JSON `gorm:"column:ui_settings;not null" json:"ui_settings"`
	CreatedAt  DateTime       `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt  DateTime       `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMUISettings) TableName() string {
	return "LiteLLM_UISettings"
}

func (m *LiteLLMUISettings) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMUISettings) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMConfigOverrides struct {
	ConfigType  string         `gorm:"column:config_type;primaryKey" json:"config_type"`
	ConfigValue datatypes.JSON `gorm:"column:config_value;not null" json:"config_value"`
	CreatedAt   DateTime       `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt   DateTime       `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMConfigOverrides) TableName() string {
	return "LiteLLM_ConfigOverrides"
}

func (m *LiteLLMConfigOverrides) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMConfigOverrides) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMSkillsTable struct {
	SkillID       string         `gorm:"column:skill_id;primaryKey" json:"skill_id"`
	DisplayTitle  *string        `gorm:"column:display_title" json:"display_title"`
	Description   *string        `gorm:"column:description" json:"description"`
	Instructions  *string        `gorm:"column:instructions" json:"instructions"`
	Source        *string        `gorm:"column:source;default:'custom';not null" json:"source"`
	LatestVersion *string        `gorm:"column:latest_version" json:"latest_version"`
	FileContent   []byte         `gorm:"column:file_content" json:"file_content"`
	FileName      *string        `gorm:"column:file_name" json:"file_name"`
	FileType      *string        `gorm:"column:file_type" json:"file_type"`
	Metadata      datatypes.JSON `gorm:"column:metadata;default:'{}'" json:"metadata"`
	CreatedAt     DateTime       `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy     *string        `gorm:"column:created_by" json:"created_by"`
	UpdatedAt     DateTime       `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy     *string        `gorm:"column:updated_by" json:"updated_by"`
}

func (LiteLLMSkillsTable) TableName() string {
	return "LiteLLM_SkillsTable"
}

func (m *LiteLLMSkillsTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.SkillID == "" {
		m.SkillID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMSkillsTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMPolicyTable struct {
	PolicyID         string             `gorm:"column:policy_id;primaryKey" json:"policy_id"`
	PolicyName       string             `gorm:"column:policy_name;uniqueIndex:LiteLLM_PolicyTable_policy_name_version_number_key,priority:1;index:LiteLLM_PolicyTable_policy_name_version_status_idx,priority:1;not null" json:"policy_name"`
	VersionNumber    *int               `gorm:"column:version_number;uniqueIndex:LiteLLM_PolicyTable_policy_name_version_number_key,priority:2;size:32;default:1;not null" json:"version_number"`
	VersionStatus    *string            `gorm:"column:version_status;index:LiteLLM_PolicyTable_policy_name_version_status_idx,priority:2;default:'production';not null" json:"version_status"`
	ParentVersionID  *string            `gorm:"column:parent_version_id" json:"parent_version_id"`
	IsLatest         *bool              `gorm:"column:is_latest;default:true;not null" json:"is_latest"`
	PublishedAt      *DateTime          `gorm:"column:published_at;type:timestamp(3)" json:"published_at"`
	ProductionAt     *DateTime          `gorm:"column:production_at;type:timestamp(3)" json:"production_at"`
	Inherit          *string            `gorm:"column:inherit" json:"inherit"`
	Description      *string            `gorm:"column:description" json:"description"`
	GuardrailsAdd    ScalarList[string] `gorm:"column:guardrails_add;type:text[]" json:"guardrails_add"`
	GuardrailsRemove ScalarList[string] `gorm:"column:guardrails_remove;type:text[]" json:"guardrails_remove"`
	Condition        datatypes.JSON     `gorm:"column:condition;default:'{}'" json:"condition"`
	Pipeline         datatypes.JSON     `gorm:"column:pipeline" json:"pipeline"`
	CreatedAt        DateTime           `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy        *string            `gorm:"column:created_by" json:"created_by"`
	UpdatedAt        DateTime           `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy        *string            `gorm:"column:updated_by" json:"updated_by"`
}

func (LiteLLMPolicyTable) TableName() string {
	return "LiteLLM_PolicyTable"
}

func (m *LiteLLMPolicyTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.PolicyID == "" {
		m.PolicyID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMPolicyTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMPolicyAttachmentTable struct {
	AttachmentID string             `gorm:"column:attachment_id;primaryKey" json:"attachment_id"`
	PolicyName   string             `gorm:"column:policy_name;not null" json:"policy_name"`
	Scope        *string            `gorm:"column:scope" json:"scope"`
	Teams        ScalarList[string] `gorm:"column:teams;type:text[]" json:"teams"`
	Keys         ScalarList[string] `gorm:"column:keys;type:text[]" json:"keys"`
	Models       ScalarList[string] `gorm:"column:models;type:text[]" json:"models"`
	Tags         ScalarList[string] `gorm:"column:tags;type:text[]" json:"tags"`
	Priority     *int               `gorm:"column:priority;size:32" json:"priority"`
	IsDefault    bool               `gorm:"column:is_default;default:false;not null" json:"is_default"`
	CreatedAt    DateTime           `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy    *string            `gorm:"column:created_by" json:"created_by"`
	UpdatedAt    DateTime           `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy    *string            `gorm:"column:updated_by" json:"updated_by"`
}

func (LiteLLMPolicyAttachmentTable) TableName() string {
	return "LiteLLM_PolicyAttachmentTable"
}

func (m *LiteLLMPolicyAttachmentTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.AttachmentID == "" {
		m.AttachmentID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMPolicyAttachmentTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMToolTable struct {
	ToolID       string         `gorm:"column:tool_id;primaryKey" json:"tool_id"`
	ToolName     string         `gorm:"column:tool_name;uniqueIndex:LiteLLM_ToolTable_tool_name_key;not null" json:"tool_name"`
	Origin       *string        `gorm:"column:origin" json:"origin"`
	InputPolicy  *string        `gorm:"column:input_policy;index:LiteLLM_ToolTable_input_policy_idx;default:'untrusted';not null" json:"input_policy"`
	OutputPolicy *string        `gorm:"column:output_policy;index:LiteLLM_ToolTable_output_policy_idx;default:'untrusted';not null" json:"output_policy"`
	CallCount    int            `gorm:"column:call_count;size:32;default:0;not null" json:"call_count"`
	Assignments  datatypes.JSON `gorm:"column:assignments;default:'{}'" json:"assignments"`
	KeyHash      *string        `gorm:"column:key_hash" json:"key_hash"`
	TeamID       *string        `gorm:"column:team_id;index:LiteLLM_ToolTable_team_id_idx" json:"team_id"`
	KeyAlias     *string        `gorm:"column:key_alias" json:"key_alias"`
	UserAgent    *string        `gorm:"column:user_agent" json:"user_agent"`
	LastUsedAt   *DateTime      `gorm:"column:last_used_at;type:timestamp(3)" json:"last_used_at"`
	CreatedAt    DateTime       `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy    *string        `gorm:"column:created_by" json:"created_by"`
	UpdatedAt    DateTime       `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy    *string        `gorm:"column:updated_by" json:"updated_by"`
}

func (LiteLLMToolTable) TableName() string {
	return "LiteLLM_ToolTable"
}

func (m *LiteLLMToolTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ToolID == "" {
		m.ToolID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMToolTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMAccessGroupTable struct {
	AccessGroupID        string             `gorm:"column:access_group_id;primaryKey" json:"access_group_id"`
	AccessGroupName      string             `gorm:"column:access_group_name;uniqueIndex:LiteLLM_AccessGroupTable_access_group_name_key;not null" json:"access_group_name"`
	Description          *string            `gorm:"column:description" json:"description"`
	AccessModelNames     ScalarList[string] `gorm:"column:access_model_names;type:text[]" json:"access_model_names"`
	AccessMcpServerIds   ScalarList[string] `gorm:"column:access_mcp_server_ids;type:text[]" json:"access_mcp_server_ids"`
	McpToolPermissions   datatypes.JSON     `gorm:"column:mcp_tool_permissions" json:"mcp_tool_permissions"`
	AccessAgentIds       ScalarList[string] `gorm:"column:access_agent_ids;type:text[]" json:"access_agent_ids"`
	AccessSkillNames     ScalarList[string] `gorm:"column:access_skill_names;type:text[]" json:"access_skill_names"`
	AccessVectorStoreIds ScalarList[string] `gorm:"column:access_vector_store_ids;type:text[]" json:"access_vector_store_ids"`
	AssignedTeamIds      ScalarList[string] `gorm:"column:assigned_team_ids;type:text[]" json:"assigned_team_ids"`
	AssignedKeyIds       ScalarList[string] `gorm:"column:assigned_key_ids;type:text[]" json:"assigned_key_ids"`
	CreatedAt            DateTime           `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy            *string            `gorm:"column:created_by" json:"created_by"`
	UpdatedAt            DateTime           `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy            *string            `gorm:"column:updated_by" json:"updated_by"`
}

func (LiteLLMAccessGroupTable) TableName() string {
	return "LiteLLM_AccessGroupTable"
}

func (m *LiteLLMAccessGroupTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.AccessGroupID == "" {
		m.AccessGroupID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMAccessGroupTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMClaudeCodePluginTable struct {
	ID                     string                            `gorm:"column:id;primaryKey" json:"id"`
	Name                   string                            `gorm:"column:name;uniqueIndex:LiteLLM_ClaudeCodePluginTable_name_key;not null" json:"name"`
	Version                *string                           `gorm:"column:version" json:"version"`
	Description            *string                           `gorm:"column:description" json:"description"`
	ManifestJSON           *string                           `gorm:"column:manifest_json" json:"manifest_json"`
	FilesJSON              *string                           `gorm:"column:files_json;default:'{}'" json:"files_json"`
	Enabled                *bool                             `gorm:"column:enabled;default:true;not null" json:"enabled"`
	CreatedAt              *DateTime                         `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false" json:"created_at"`
	UpdatedAt              *DateTime                         `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false" json:"updated_at"`
	CreatedBy              *string                           `gorm:"column:created_by" json:"created_by"`
	AnonymousDownloadCount int64                             `gorm:"column:anonymous_download_count;default:0;not null" json:"anonymous_download_count"`
	Versions               []LiteLLMClaudeCodePluginVersion  `gorm:"foreignKey:PluginID;constraint:LiteLLM_ClaudeCodePluginVersion_plugin_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	Downloads              []LiteLLMClaudeCodePluginDownload `gorm:"foreignKey:PluginID;constraint:LiteLLM_ClaudeCodePluginDownload_plugin_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	UploadedArchive        *LiteLLMClaudeCodePluginUpload    `gorm:"foreignKey:PluginName;references:Name;constraint:LiteLLM_ClaudeCodePluginUpload_plugin_name_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
}

func (LiteLLMClaudeCodePluginTable) TableName() string {
	return "LiteLLM_ClaudeCodePluginTable"
}

func (m *LiteLLMClaudeCodePluginTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.CreatedAt == nil {
		m.CreatedAt = &DateTime{Time: now}
	}
	if m.UpdatedAt == nil {
		m.UpdatedAt = &DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMClaudeCodePluginTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", &DateTime{Time: now})
	}
	return nil
}

type LiteLLMClaudeCodePluginVersion struct {
	ID               string                        `gorm:"column:id;primaryKey" json:"id"`
	PluginID         string                        `gorm:"column:plugin_id;uniqueIndex:LiteLLM_ClaudeCodePluginVersion_plugin_id_version_key,priority:1;index:LiteLLM_ClaudeCodePluginVersion_plugin_id_published_at_idx,priority:1;not null" json:"plugin_id"`
	Version          *string                       `gorm:"column:version;uniqueIndex:LiteLLM_ClaudeCodePluginVersion_plugin_id_version_key,priority:2" json:"version"`
	Description      *string                       `gorm:"column:description" json:"description"`
	ManifestJSON     *string                       `gorm:"column:manifest_json" json:"manifest_json"`
	PublishedAt      *DateTime                     `gorm:"column:published_at;index:LiteLLM_ClaudeCodePluginVersion_plugin_id_published_at_idx,priority:2;type:timestamp(3)" json:"published_at"`
	PublishedBy      *string                       `gorm:"column:published_by" json:"published_by"`
	ArchiveAvailable bool                          `gorm:"column:archive_available;default:false;not null" json:"archive_available"`
	Content          []byte                        `gorm:"column:content" json:"content"`
	Plugin           *LiteLLMClaudeCodePluginTable `gorm:"foreignKey:PluginID;belongsTo"`
}

func (LiteLLMClaudeCodePluginVersion) TableName() string {
	return "LiteLLM_ClaudeCodePluginVersion"
}

func (m *LiteLLMClaudeCodePluginVersion) BeforeCreate(_ *gorm.DB) error {
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	return nil
}

type LiteLLMSkillSubmission struct {
	ID              string    `gorm:"column:id;primaryKey;index:LiteLLM_SkillSubmission_submitted_by_created_at_id_idx,priority:3,sort:desc;index:LiteLLM_SkillSubmission_submitted_by_status_created_at_id_idx,priority:4,sort:desc;index:LiteLLM_SkillSubmission_status_created_at_id_idx,priority:3,sort:desc;index:LiteLLM_SkillSubmission_created_at_id_idx,priority:2,sort:desc" json:"id"`
	PluginName      string    `gorm:"column:plugin_name;not null" json:"plugin_name"`
	Operation       string    `gorm:"column:operation;not null" json:"operation"`
	Status          *string   `gorm:"column:status;index:LiteLLM_SkillSubmission_submitted_by_status_created_at_id_idx,priority:2;index:LiteLLM_SkillSubmission_status_created_at_id_idx,priority:1;default:'pending_review';not null" json:"status"`
	ProposalJSON    string    `gorm:"column:proposal_json;not null" json:"proposal_json"`
	ArchiveContent  []byte    `gorm:"column:archive_content" json:"archive_content"`
	SubmittedBy     string    `gorm:"column:submitted_by;index:LiteLLM_SkillSubmission_submitted_by_created_at_id_idx,priority:1;index:LiteLLM_SkillSubmission_submitted_by_status_created_at_id_idx,priority:1;not null" json:"submitted_by"`
	CreatedAt       DateTime  `gorm:"column:created_at;index:LiteLLM_SkillSubmission_submitted_by_created_at_id_idx,priority:2,sort:desc;index:LiteLLM_SkillSubmission_submitted_by_status_created_at_id_idx,priority:3,sort:desc;index:LiteLLM_SkillSubmission_status_created_at_id_idx,priority:2,sort:desc;index:LiteLLM_SkillSubmission_created_at_id_idx,priority:1,sort:desc;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	BasePluginID    *string   `gorm:"column:base_plugin_id" json:"base_plugin_id"`
	BaseUpdatedAt   *DateTime `gorm:"column:base_updated_at;type:timestamp(3)" json:"base_updated_at"`
	ReviewedBy      *string   `gorm:"column:reviewed_by" json:"reviewed_by"`
	ReviewedAt      *DateTime `gorm:"column:reviewed_at;type:timestamp(3)" json:"reviewed_at"`
	RejectionReason *string   `gorm:"column:rejection_reason" json:"rejection_reason"`
	ScanJSON        *string   `gorm:"column:scan_json" json:"scan_json"`
}

func (LiteLLMSkillSubmission) TableName() string {
	return "LiteLLM_SkillSubmission"
}

func (m *LiteLLMSkillSubmission) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMClaudeCodePluginDownload struct {
	ID            int64                         `gorm:"column:id;primaryKey;autoIncrement;index:LiteLLM_ClaudeCodePluginDownload_plugin_id_id_idx,priority:2" json:"id"`
	PluginID      string                        `gorm:"column:plugin_id;index:LiteLLM_ClaudeCodePluginDownload_plugin_id_id_idx,priority:1;not null" json:"plugin_id"`
	DownloadedAt  DateTime                      `gorm:"column:downloaded_at;type:timestamp(3);default:CURRENT_TIMESTAMP;not null" json:"downloaded_at"`
	Version       *string                       `gorm:"column:version" json:"version"`
	Digest        string                        `gorm:"column:digest;not null" json:"digest"`
	Authenticated bool                          `gorm:"column:authenticated;not null" json:"authenticated"`
	UserID        *string                       `gorm:"column:user_id" json:"user_id"`
	UserEmail     *string                       `gorm:"column:user_email" json:"user_email"`
	KeyAlias      *string                       `gorm:"column:key_alias" json:"key_alias"`
	TeamID        *string                       `gorm:"column:team_id" json:"team_id"`
	TeamAlias     *string                       `gorm:"column:team_alias" json:"team_alias"`
	Plugin        *LiteLLMClaudeCodePluginTable `gorm:"foreignKey:PluginID;belongsTo"`
}

func (LiteLLMClaudeCodePluginDownload) TableName() string {
	return "LiteLLM_ClaudeCodePluginDownload"
}

func (m *LiteLLMClaudeCodePluginDownload) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.DownloadedAt.IsZero() {
		m.DownloadedAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMClaudeCodePluginUpload struct {
	PluginName string                        `gorm:"column:plugin_name;primaryKey" json:"plugin_name"`
	Content    []byte                        `gorm:"column:content;not null" json:"content"`
	Plugin     *LiteLLMClaudeCodePluginTable `gorm:"foreignKey:PluginName;references:Name;belongsTo"`
}

func (LiteLLMClaudeCodePluginUpload) TableName() string {
	return "LiteLLM_ClaudeCodePluginUpload"
}

type LiteLLMMemoryTable struct {
	VectorKey      *string             `gorm:"column:vector_key" json:"vector_key"`
	EmbeddingModel *string             `gorm:"column:embedding_model" json:"embedding_model"`
	Embedding      ScalarList[float64] `gorm:"column:embedding;type:double precision[]" json:"embedding"`
	Scope          *string             `gorm:"column:scope;index:LiteLLM_MemoryTable_scope_scope_id_updated_at_idx,priority:1" json:"scope"`
	ScopeID        *string             `gorm:"column:scope_id;index:LiteLLM_MemoryTable_scope_scope_id_updated_at_idx,priority:2" json:"scope_id"`
	MemoryID       string              `gorm:"column:memory_id;primaryKey" json:"memory_id"`
	Key            string              `gorm:"column:key;uniqueIndex:LiteLLM_MemoryTable_key_key;not null" json:"key"`
	Value          string              `gorm:"column:value;not null" json:"value"`
	Metadata       datatypes.JSON      `gorm:"column:metadata" json:"metadata"`
	UserID         *string             `gorm:"column:user_id;index:LiteLLM_MemoryTable_user_id_idx" json:"user_id"`
	TeamID         *string             `gorm:"column:team_id;index:LiteLLM_MemoryTable_team_id_idx" json:"team_id"`
	CreatedAt      DateTime            `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy      *string             `gorm:"column:created_by" json:"created_by"`
	UpdatedAt      DateTime            `gorm:"column:updated_at;index:LiteLLM_MemoryTable_scope_scope_id_updated_at_idx,priority:3;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy      *string             `gorm:"column:updated_by" json:"updated_by"`
}

func (LiteLLMMemoryTable) TableName() string {
	return "LiteLLM_MemoryTable"
}

func (m *LiteLLMMemoryTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.MemoryID == "" {
		m.MemoryID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMMemoryTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMArtifactTable struct {
	ArtifactID string                        `gorm:"column:artifact_id;primaryKey" json:"artifact_id"`
	UserID     string                        `gorm:"column:user_id;index:LiteLLM_ArtifactTable_user_id_idx;not null" json:"user_id"`
	TeamID     *string                       `gorm:"column:team_id;index:LiteLLM_ArtifactTable_team_id_idx" json:"team_id"`
	Title      string                        `gorm:"column:title;not null" json:"title"`
	Visibility *string                       `gorm:"column:visibility;default:'private';not null" json:"visibility"`
	Format     *string                       `gorm:"column:format;default:'html';not null" json:"format"`
	StorageURL *string                       `gorm:"column:storage_url" json:"storage_url"`
	CreatedAt  DateTime                      `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt  DateTime                      `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	Owner      *LiteLLMUserTable             `gorm:"foreignKey:UserID;references:UserID;belongsTo"`
	Team       *LiteLLMTeamTable             `gorm:"foreignKey:TeamID;references:TeamID;belongsTo"`
	Shares     []LiteLLMArtifactShareTable   `gorm:"foreignKey:ArtifactID;references:ArtifactID;constraint:LiteLLM_ArtifactShareTable_artifact_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	Pages      []LiteLLMArtifactPageTable    `gorm:"foreignKey:ArtifactID;references:ArtifactID;constraint:LiteLLM_ArtifactPageTable_artifact_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	Comments   []LiteLLMArtifactCommentTable `gorm:"foreignKey:ArtifactID;references:ArtifactID;constraint:LiteLLM_ArtifactCommentTable_artifact_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
}

func (LiteLLMArtifactTable) TableName() string {
	return "LiteLLM_ArtifactTable"
}

func (m *LiteLLMArtifactTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ArtifactID == "" {
		m.ArtifactID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMArtifactTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMArtifactPageTable struct {
	ArtifactID string                `gorm:"column:artifact_id;primaryKey" json:"artifact_id"`
	Content    string                `gorm:"column:html;not null" json:"html"`
	Artifact   *LiteLLMArtifactTable `gorm:"foreignKey:ArtifactID;references:ArtifactID;belongsTo"`
}

func (LiteLLMArtifactPageTable) TableName() string {
	return "LiteLLM_ArtifactPageTable"
}

type LiteLLMArtifactShareTable struct {
	ArtifactID string                `gorm:"column:artifact_id;primaryKey" json:"artifact_id"`
	UserID     string                `gorm:"column:user_id;primaryKey;index:LiteLLM_ArtifactShareTable_user_id_idx" json:"user_id"`
	Artifact   *LiteLLMArtifactTable `gorm:"foreignKey:ArtifactID;references:ArtifactID;belongsTo"`
	User       *LiteLLMUserTable     `gorm:"foreignKey:UserID;references:UserID;belongsTo"`
}

func (LiteLLMArtifactShareTable) TableName() string {
	return "LiteLLM_ArtifactShareTable"
}

type LiteLLMArtifactCommentTable struct {
	ArtifactID  string                        `gorm:"column:artifact_id;primaryKey;index:artifact_comment_thread_idx,priority:1" json:"artifact_id"`
	CommentID   string                        `gorm:"column:comment_id;primaryKey" json:"comment_id"`
	UserID      *string                       `gorm:"column:user_id;index:LiteLLM_ArtifactCommentTable_user_id_idx" json:"user_id"`
	ParentID    *string                       `gorm:"column:parent_id;index:artifact_comment_thread_idx,priority:2" json:"parent_id"`
	Body        *string                       `gorm:"column:body" json:"body"`
	ContentHash *string                       `gorm:"column:content_hash" json:"content_hash"`
	QuoteStart  *int                          `gorm:"column:quote_start;size:32" json:"quote_start"`
	QuoteEnd    *int                          `gorm:"column:quote_end;size:32" json:"quote_end"`
	Quote       *string                       `gorm:"column:quote" json:"quote"`
	Resolved    bool                          `gorm:"column:resolved;default:false;not null" json:"resolved"`
	CreatedAt   DateTime                      `gorm:"column:created_at;index:artifact_comment_thread_idx,priority:3;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	Artifact    *LiteLLMArtifactTable         `gorm:"foreignKey:ArtifactID;references:ArtifactID;belongsTo"`
	Author      *LiteLLMUserTable             `gorm:"foreignKey:UserID;references:UserID;belongsTo"`
	Parent      *LiteLLMArtifactCommentTable  `gorm:"foreignKey:ArtifactID,ParentID;references:ArtifactID,CommentID;belongsTo"`
	Replies     []LiteLLMArtifactCommentTable `gorm:"foreignKey:ArtifactID,ParentID;references:ArtifactID,CommentID;constraint:LiteLLM_ArtifactCommentTable_artifact_id_parent_id_fkey,OnUpdate:NO ACTION,OnDelete:NO ACTION"`
}

func (LiteLLMArtifactCommentTable) TableName() string {
	return "LiteLLM_ArtifactCommentTable"
}

func (m *LiteLLMArtifactCommentTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CommentID == "" {
		m.CommentID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMAdaptiveRouterState struct {
	RouterName    string   `gorm:"column:router_name;primaryKey" json:"router_name"`
	RequestType   string   `gorm:"column:request_type;primaryKey" json:"request_type"`
	ModelName     string   `gorm:"column:model_name;primaryKey" json:"model_name"`
	Alpha         float64  `gorm:"column:alpha;type:double precision;not null" json:"alpha"`
	Beta          float64  `gorm:"column:beta;type:double precision;not null" json:"beta"`
	TotalSamples  int      `gorm:"column:total_samples;size:32;default:0;not null" json:"total_samples"`
	LastUpdatedAt DateTime `gorm:"column:last_updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;not null" json:"last_updated_at"`
}

func (LiteLLMAdaptiveRouterState) TableName() string {
	return "LiteLLM_AdaptiveRouterState"
}

func (m *LiteLLMAdaptiveRouterState) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.LastUpdatedAt.IsZero() {
		m.LastUpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMAdaptiveRouterState) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("LastUpdatedAt") {
		tx.Statement.SetColumn("LastUpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMAdaptiveRouterSession struct {
	SessionID            string         `gorm:"column:session_id;primaryKey" json:"session_id"`
	RouterName           string         `gorm:"column:router_name;primaryKey" json:"router_name"`
	ModelName            string         `gorm:"column:model_name;primaryKey" json:"model_name"`
	ClassifiedType       string         `gorm:"column:classified_type;not null" json:"classified_type"`
	MisalignmentCount    int            `gorm:"column:misalignment_count;size:32;default:0;not null" json:"misalignment_count"`
	StagnationCount      int            `gorm:"column:stagnation_count;size:32;default:0;not null" json:"stagnation_count"`
	DisengagementCount   int            `gorm:"column:disengagement_count;size:32;default:0;not null" json:"disengagement_count"`
	SatisfactionCount    int            `gorm:"column:satisfaction_count;size:32;default:0;not null" json:"satisfaction_count"`
	FailureCount         int            `gorm:"column:failure_count;size:32;default:0;not null" json:"failure_count"`
	LoopCount            int            `gorm:"column:loop_count;size:32;default:0;not null" json:"loop_count"`
	ExhaustionCount      int            `gorm:"column:exhaustion_count;size:32;default:0;not null" json:"exhaustion_count"`
	LastUserContent      *string        `gorm:"column:last_user_content" json:"last_user_content"`
	LastAssistantContent *string        `gorm:"column:last_assistant_content" json:"last_assistant_content"`
	ToolCallHistory      datatypes.JSON `gorm:"column:tool_call_history;default:'[]';not null" json:"tool_call_history"`
	PendingToolCalls     datatypes.JSON `gorm:"column:pending_tool_calls;default:'{}';not null" json:"pending_tool_calls"`
	TurnCount            int            `gorm:"column:turn_count;size:32;default:0;not null" json:"turn_count"`
	LastProcessedTurn    *int           `gorm:"column:last_processed_turn;size:32;default:-1;not null" json:"last_processed_turn"`
	CleanCreditAwarded   bool           `gorm:"column:clean_credit_awarded;default:false;not null" json:"clean_credit_awarded"`
	TerminalStatus       *int           `gorm:"column:terminal_status;size:32" json:"terminal_status"`
	LastActivityAt       DateTime       `gorm:"column:last_activity_at;index:idx_adaptive_router_session_activity;type:timestamp(3);default:CURRENT_TIMESTAMP;not null" json:"last_activity_at"`
}

func (LiteLLMAdaptiveRouterSession) TableName() string {
	return "LiteLLM_AdaptiveRouterSession"
}

func (m *LiteLLMAdaptiveRouterSession) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.LastActivityAt.IsZero() {
		m.LastActivityAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMAdaptiveRouterSession) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("LastActivityAt") {
		tx.Statement.SetColumn("LastActivityAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMAutoRouterBaselineComparison struct {
	Scope             string    `gorm:"column:scope;primaryKey" json:"scope"`
	APIKey            string    `gorm:"column:api_key;index:idx_autorouter_baseline_scope,priority:1;not null" json:"api_key"`
	SessionID         string    `gorm:"column:session_id;index:idx_autorouter_baseline_scope,priority:2;not null" json:"session_id"`
	RouterName        string    `gorm:"column:router_name;index:idx_autorouter_baseline_scope,priority:3;not null" json:"router_name"`
	InitialEquivalent bool      `gorm:"column:initial_equivalent;not null" json:"initial_equivalent"`
	Revision          int64     `gorm:"column:revision;default:0;not null" json:"revision"`
	PublishedRevision int64     `gorm:"column:published_revision;default:0;not null" json:"published_revision"`
	History           *string   `gorm:"column:history" json:"history"`
	AttemptedAt       *DateTime `gorm:"column:attempted_at;type:timestamp(3)" json:"attempted_at"`
	Retired           bool      `gorm:"column:retired;default:false;not null" json:"retired"`
	UpdatedAt         DateTime  `gorm:"column:updated_at;index:idx_autorouter_baseline_updated;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMAutoRouterBaselineComparison) TableName() string {
	return "LiteLLM_AutoRouterBaselineComparison"
}

func (m *LiteLLMAutoRouterBaselineComparison) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMAutoRouterBaselineObservation struct {
	RequestID   string  `gorm:"column:request_id;primaryKey;index:idx_autorouter_baseline_event_order,priority:3" json:"request_id"`
	Scope       string  `gorm:"column:scope;index:idx_autorouter_baseline_event_order,priority:1;index:idx_autorouter_baseline_event_revision,priority:1;not null" json:"scope"`
	StartedAt   float64 `gorm:"column:started_at;index:idx_autorouter_baseline_event_order,priority:2;index:idx_autorouter_baseline_event_revision,priority:3;type:double precision;not null" json:"started_at"`
	Revision    int64   `gorm:"column:revision;index:idx_autorouter_baseline_event_revision,priority:2;not null" json:"revision"`
	Data        string  `gorm:"column:data;not null" json:"data"`
	Publication *string `gorm:"column:publication" json:"publication"`
	Conflicted  bool    `gorm:"column:conflicted;default:false;not null" json:"conflicted"`
}

func (LiteLLMAutoRouterBaselineObservation) TableName() string {
	return "LiteLLM_AutoRouterBaselineObservation"
}

type LiteLLMAutoRouterSession struct {
	APIKey                         string         `gorm:"column:api_key;primaryKey" json:"api_key"`
	SessionID                      string         `gorm:"column:session_id;primaryKey" json:"session_id"`
	RouterName                     string         `gorm:"column:router_name;primaryKey" json:"router_name"`
	RouterType                     string         `gorm:"column:router_type;not null" json:"router_type"`
	FirstTurnAt                    DateTime       `gorm:"column:first_turn_at;type:timestamp(3);not null" json:"first_turn_at"`
	LastTurnAt                     DateTime       `gorm:"column:last_turn_at;index:idx_autorouter_session_last_turn;type:timestamp(3);not null" json:"last_turn_at"`
	LastModel                      string         `gorm:"column:last_model;not null" json:"last_model"`
	Models                         datatypes.JSON `gorm:"column:models;default:'{}';not null" json:"models"`
	Turns                          int            `gorm:"column:turns;size:32;default:0;not null" json:"turns"`
	UnorderedTurns                 int            `gorm:"column:unordered_turns;size:32;default:0;not null" json:"unordered_turns"`
	CoveredTurns                   int            `gorm:"column:covered_turns;size:32;default:0;not null" json:"covered_turns"`
	CacheHits                      int            `gorm:"column:cache_hits;size:32;default:0;not null" json:"cache_hits"`
	SameModelTurns                 int            `gorm:"column:same_model_turns;size:32;default:0;not null" json:"same_model_turns"`
	SameModelHits                  int            `gorm:"column:same_model_hits;size:32;default:0;not null" json:"same_model_hits"`
	FirstVisitTurns                int            `gorm:"column:first_visit_turns;size:32;default:0;not null" json:"first_visit_turns"`
	FirstVisitHits                 int            `gorm:"column:first_visit_hits;size:32;default:0;not null" json:"first_visit_hits"`
	ReturnTurns                    int            `gorm:"column:return_turns;size:32;default:0;not null" json:"return_turns"`
	ReturnHits                     int            `gorm:"column:return_hits;size:32;default:0;not null" json:"return_hits"`
	ReturnExpiredMisses            int            `gorm:"column:return_expired_misses;size:32;default:0;not null" json:"return_expired_misses"`
	ReturnWithinTTLMisses          int            `gorm:"column:return_within_ttl_misses;size:32;default:0;not null" json:"return_within_ttl_misses"`
	TTL5mTurns                     int            `gorm:"column:ttl_5m_turns;size:32;default:0;not null" json:"ttl_5m_turns"`
	TTL1hTurns                     int            `gorm:"column:ttl_1h_turns;size:32;default:0;not null" json:"ttl_1h_turns"`
	TotalTokens                    int64          `gorm:"column:total_tokens;default:0;not null" json:"total_tokens"`
	Spend                          float64        `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	SavedSpend                     float64        `gorm:"column:saved_spend;type:double precision;default:0;not null" json:"saved_spend"`
	SavingsEstimatedTurns          int            `gorm:"column:savings_estimated_turns;size:32;default:0;not null" json:"savings_estimated_turns"`
	SavingsEstimatedActualSpend    float64        `gorm:"column:savings_estimated_actual_spend;type:double precision;default:0;not null" json:"savings_estimated_actual_spend"`
	SavingsEstimatedSavedSpend     float64        `gorm:"column:savings_estimated_saved_spend;type:double precision;default:0;not null" json:"savings_estimated_saved_spend"`
	SavingsEstimatedBaselineModels datatypes.JSON `gorm:"column:savings_estimated_baseline_models;default:'{}';not null" json:"savings_estimated_baseline_models"`
	ClassifierCost                 float64        `gorm:"column:classifier_cost;type:double precision;default:0;not null" json:"classifier_cost"`
	ClassifierCostRecordedTurns    int            `gorm:"column:classifier_cost_recorded_turns;size:32;default:0;not null" json:"classifier_cost_recorded_turns"`
	TierTurns                      datatypes.JSON `gorm:"column:tier_turns;default:'{}';not null" json:"tier_turns"`
	BaselineModels                 datatypes.JSON `gorm:"column:baseline_models;default:'{}';not null" json:"baseline_models"`
}

func (LiteLLMAutoRouterSession) TableName() string {
	return "LiteLLM_AutoRouterSession"
}

type LiteLLMAutoRouterUserSession struct {
	UserID                         string         `gorm:"column:user_id;primaryKey;index:idx_autorouter_user_session_user_last_turn,priority:1" json:"user_id"`
	APIKey                         string         `gorm:"column:api_key;primaryKey" json:"api_key"`
	SessionID                      string         `gorm:"column:session_id;primaryKey" json:"session_id"`
	RouterName                     string         `gorm:"column:router_name;primaryKey" json:"router_name"`
	RouterType                     string         `gorm:"column:router_type;not null" json:"router_type"`
	FirstTurnAt                    DateTime       `gorm:"column:first_turn_at;type:timestamp(3);not null" json:"first_turn_at"`
	LastTurnAt                     DateTime       `gorm:"column:last_turn_at;index:idx_autorouter_user_session_last_turn;index:idx_autorouter_user_session_user_last_turn,priority:2;type:timestamp(3);not null" json:"last_turn_at"`
	LastModel                      string         `gorm:"column:last_model;not null" json:"last_model"`
	Models                         datatypes.JSON `gorm:"column:models;default:'{}';not null" json:"models"`
	Turns                          int            `gorm:"column:turns;size:32;default:0;not null" json:"turns"`
	UnorderedTurns                 int            `gorm:"column:unordered_turns;size:32;default:0;not null" json:"unordered_turns"`
	CoveredTurns                   int            `gorm:"column:covered_turns;size:32;default:0;not null" json:"covered_turns"`
	CacheHits                      int            `gorm:"column:cache_hits;size:32;default:0;not null" json:"cache_hits"`
	SameModelTurns                 int            `gorm:"column:same_model_turns;size:32;default:0;not null" json:"same_model_turns"`
	SameModelHits                  int            `gorm:"column:same_model_hits;size:32;default:0;not null" json:"same_model_hits"`
	FirstVisitTurns                int            `gorm:"column:first_visit_turns;size:32;default:0;not null" json:"first_visit_turns"`
	FirstVisitHits                 int            `gorm:"column:first_visit_hits;size:32;default:0;not null" json:"first_visit_hits"`
	ReturnTurns                    int            `gorm:"column:return_turns;size:32;default:0;not null" json:"return_turns"`
	ReturnHits                     int            `gorm:"column:return_hits;size:32;default:0;not null" json:"return_hits"`
	ReturnExpiredMisses            int            `gorm:"column:return_expired_misses;size:32;default:0;not null" json:"return_expired_misses"`
	ReturnWithinTTLMisses          int            `gorm:"column:return_within_ttl_misses;size:32;default:0;not null" json:"return_within_ttl_misses"`
	TTL5mTurns                     int            `gorm:"column:ttl_5m_turns;size:32;default:0;not null" json:"ttl_5m_turns"`
	TTL1hTurns                     int            `gorm:"column:ttl_1h_turns;size:32;default:0;not null" json:"ttl_1h_turns"`
	TotalTokens                    int64          `gorm:"column:total_tokens;default:0;not null" json:"total_tokens"`
	Spend                          float64        `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	SavedSpend                     float64        `gorm:"column:saved_spend;type:double precision;default:0;not null" json:"saved_spend"`
	SavingsEstimatedTurns          int            `gorm:"column:savings_estimated_turns;size:32;default:0;not null" json:"savings_estimated_turns"`
	SavingsEstimatedActualSpend    float64        `gorm:"column:savings_estimated_actual_spend;type:double precision;default:0;not null" json:"savings_estimated_actual_spend"`
	SavingsEstimatedSavedSpend     float64        `gorm:"column:savings_estimated_saved_spend;type:double precision;default:0;not null" json:"savings_estimated_saved_spend"`
	SavingsEstimatedBaselineModels datatypes.JSON `gorm:"column:savings_estimated_baseline_models;default:'{}';not null" json:"savings_estimated_baseline_models"`
	ClassifierCost                 float64        `gorm:"column:classifier_cost;type:double precision;default:0;not null" json:"classifier_cost"`
	ClassifierCostRecordedTurns    int            `gorm:"column:classifier_cost_recorded_turns;size:32;default:0;not null" json:"classifier_cost_recorded_turns"`
	TierTurns                      datatypes.JSON `gorm:"column:tier_turns;default:'{}';not null" json:"tier_turns"`
	BaselineModels                 datatypes.JSON `gorm:"column:baseline_models;default:'{}';not null" json:"baseline_models"`
}

func (LiteLLMAutoRouterUserSession) TableName() string {
	return "LiteLLM_AutoRouterUserSession"
}

type LiteLLMAutoRouterDailySpend struct {
	Date                        string  `gorm:"column:date;primaryKey" json:"date"`
	APIKey                      string  `gorm:"column:api_key;primaryKey" json:"api_key"`
	UserID                      string  `gorm:"column:user_id;primaryKey" json:"user_id"`
	RouterName                  string  `gorm:"column:router_name;primaryKey" json:"router_name"`
	RouterType                  string  `gorm:"column:router_type;primaryKey" json:"router_type"`
	Turns                       int     `gorm:"column:turns;size:32;default:0;not null" json:"turns"`
	TotalTokens                 int64   `gorm:"column:total_tokens;default:0;not null" json:"total_tokens"`
	TokenRecordedTurns          int     `gorm:"column:token_recorded_turns;size:32;default:0;not null" json:"token_recorded_turns"`
	Spend                       float64 `gorm:"column:spend;type:double precision;default:0;not null" json:"spend"`
	SavedSpend                  float64 `gorm:"column:saved_spend;type:double precision;default:0;not null" json:"saved_spend"`
	SavingsEstimatedTurns       int     `gorm:"column:savings_estimated_turns;size:32;default:0;not null" json:"savings_estimated_turns"`
	SavingsEstimatedActualSpend float64 `gorm:"column:savings_estimated_actual_spend;type:double precision;default:0;not null" json:"savings_estimated_actual_spend"`
	SavingsEstimatedSavedSpend  float64 `gorm:"column:savings_estimated_saved_spend;type:double precision;default:0;not null" json:"savings_estimated_saved_spend"`
	ClassifierCost              float64 `gorm:"column:classifier_cost;type:double precision;default:0;not null" json:"classifier_cost"`
	ClassifierCostRecordedTurns int     `gorm:"column:classifier_cost_recorded_turns;size:32;default:0;not null" json:"classifier_cost_recorded_turns"`
}

func (LiteLLMAutoRouterDailySpend) TableName() string {
	return "LiteLLM_AutoRouterDailySpend"
}

type LiteLLMShadowEvalJob struct {
	ID               string             `gorm:"column:id;primaryKey" json:"id"`
	GroupID          string             `gorm:"column:group_id;index:LiteLLM_ShadowEvalJob_group_id_idx;not null" json:"group_id"`
	TargetType       *string            `gorm:"column:target_type;index:LiteLLM_ShadowEvalJob_target_type_target_id_idx,priority:1;default:'key';not null" json:"target_type"`
	TargetID         string             `gorm:"column:target_id;index:LiteLLM_ShadowEvalJob_target_type_target_id_idx,priority:2;not null" json:"target_id"`
	RouterName       string             `gorm:"column:router_name;not null" json:"router_name"`
	RouterNames      ScalarList[string] `gorm:"column:router_names;type:text[]" json:"router_names"`
	Models           ScalarList[string] `gorm:"column:models;type:text[]" json:"models"`
	Direction        *string            `gorm:"column:direction;default:'forward';not null" json:"direction"`
	BaselineModel    *string            `gorm:"column:baseline_model" json:"baseline_model"`
	SkipSameModel    bool               `gorm:"column:skip_same_model;default:false;not null" json:"skip_same_model"`
	JudgeModel       string             `gorm:"column:judge_model;not null" json:"judge_model"`
	ShadowPercentage float64            `gorm:"column:shadow_percentage;type:double precision;not null" json:"shadow_percentage"`
	MaxTurns         int                `gorm:"column:max_turns;size:32;not null" json:"max_turns"`
	MaxBudget        *float64           `gorm:"column:max_budget;type:double precision" json:"max_budget"`
	CreatedAt        DateTime           `gorm:"column:created_at;index:LiteLLM_ShadowEvalJob_created_at_idx;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy        *string            `gorm:"column:created_by" json:"created_by"`
	EndsAt           DateTime           `gorm:"column:ends_at;type:timestamp(3);not null" json:"ends_at"`
	StoppedAt        *DateTime          `gorm:"column:stopped_at;type:timestamp(3)" json:"stopped_at"`
	StoppedBy        *string            `gorm:"column:stopped_by" json:"stopped_by"`
	Rubric           *string            `gorm:"column:rubric" json:"rubric"`
	RubricVersion    *int               `gorm:"column:rubric_version;size:32" json:"rubric_version"`
}

func (LiteLLMShadowEvalJob) TableName() string {
	return "LiteLLM_ShadowEvalJob"
}

func (m *LiteLLMShadowEvalJob) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = cuid.New()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMShadowEvalAttempt struct {
	ID                   string   `gorm:"column:id;primaryKey" json:"id"`
	JobID                string   `gorm:"column:job_id;index:LiteLLM_ShadowEvalAttempt_job_id_idx;not null" json:"job_id"`
	RequestID            string   `gorm:"column:request_id;not null" json:"request_id"`
	Outcome              string   `gorm:"column:outcome;not null" json:"outcome"`
	RouterName           *string  `gorm:"column:router_name" json:"router_name"`
	Tier                 *string  `gorm:"column:tier" json:"tier"`
	RealModel            *string  `gorm:"column:real_model" json:"real_model"`
	ShadowModel          *string  `gorm:"column:shadow_model" json:"shadow_model"`
	Confidence           *float64 `gorm:"column:confidence;type:double precision" json:"confidence"`
	JudgeCost            float64  `gorm:"column:judge_cost;type:double precision;default:0;not null" json:"judge_cost"`
	ShadowCost           float64  `gorm:"column:shadow_cost;type:double precision;default:0;not null" json:"shadow_cost"`
	RealCost             *float64 `gorm:"column:real_cost;type:double precision" json:"real_cost"`
	RealClassifierCost   float64  `gorm:"column:real_classifier_cost;type:double precision;default:0;not null" json:"real_classifier_cost"`
	ShadowClassifierCost float64  `gorm:"column:shadow_classifier_cost;type:double precision;default:0;not null" json:"shadow_classifier_cost"`
	RealCacheHit         bool     `gorm:"column:real_cache_hit;default:false;not null" json:"real_cache_hit"`
	RealGrade            *int     `gorm:"column:real_grade;size:32" json:"real_grade"`
	ShadowGrade          *int     `gorm:"column:shadow_grade;size:32" json:"shadow_grade"`
	Error                *string  `gorm:"column:error" json:"error"`
	CreatedAt            DateTime `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
}

func (LiteLLMShadowEvalAttempt) TableName() string {
	return "LiteLLM_ShadowEvalAttempt"
}

func (m *LiteLLMShadowEvalAttempt) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = cuid.New()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMShadowEvalFunnel struct {
	JobID       string `gorm:"column:job_id;primaryKey" json:"job_id"`
	NotSampled  int    `gorm:"column:not_sampled;size:32;default:0;not null" json:"not_sampled"`
	SameModel   int    `gorm:"column:same_model;size:32;default:0;not null" json:"same_model"`
	Unjudgeable int    `gorm:"column:unjudgeable;size:32;default:0;not null" json:"unjudgeable"`
	Shed        int    `gorm:"column:shed;size:32;default:0;not null" json:"shed"`
	Withheld    int    `gorm:"column:withheld;size:32;default:0;not null" json:"withheld"`
}

func (LiteLLMShadowEvalFunnel) TableName() string {
	return "LiteLLM_ShadowEvalFunnel"
}

type LiteLLMWorkflowRun struct {
	RunID        string                   `gorm:"column:run_id;primaryKey" json:"run_id"`
	SessionID    string                   `gorm:"column:session_id;uniqueIndex:LiteLLM_WorkflowRun_session_id_key;index:LiteLLM_WorkflowRun_session_id_idx;not null" json:"session_id"`
	WorkflowType string                   `gorm:"column:workflow_type;index:LiteLLM_WorkflowRun_workflow_type_status_idx,priority:1;not null" json:"workflow_type"`
	Status       *string                  `gorm:"column:status;index:LiteLLM_WorkflowRun_workflow_type_status_idx,priority:2;default:'pending';not null" json:"status"`
	CreatedBy    *string                  `gorm:"column:created_by;index:LiteLLM_WorkflowRun_created_by_idx" json:"created_by"`
	CreatedAt    DateTime                 `gorm:"column:created_at;index:LiteLLM_WorkflowRun_created_at_idx;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt    DateTime                 `gorm:"column:updated_at;type:timestamp(3);autoUpdateTime:false;not null" json:"updated_at"`
	Input        datatypes.JSON           `gorm:"column:input" json:"input"`
	Output       datatypes.JSON           `gorm:"column:output" json:"output"`
	Metadata     datatypes.JSON           `gorm:"column:metadata" json:"metadata"`
	Events       []LiteLLMWorkflowEvent   `gorm:"foreignKey:RunID;references:RunID;constraint:LiteLLM_WorkflowEvent_run_id_fkey,OnUpdate:CASCADE,OnDelete:RESTRICT"`
	Messages     []LiteLLMWorkflowMessage `gorm:"foreignKey:RunID;references:RunID;constraint:LiteLLM_WorkflowMessage_run_id_fkey,OnUpdate:CASCADE,OnDelete:RESTRICT"`
}

func (LiteLLMWorkflowRun) TableName() string {
	return "LiteLLM_WorkflowRun"
}

func (m *LiteLLMWorkflowRun) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.RunID == "" {
		m.RunID = uuid.NewString()
	}
	if m.SessionID == "" {
		m.SessionID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMWorkflowRun) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMWorkflowEvent struct {
	EventID        string              `gorm:"column:event_id;primaryKey" json:"event_id"`
	RunID          string              `gorm:"column:run_id;uniqueIndex:LiteLLM_WorkflowEvent_run_id_sequence_number_key,priority:1;index:LiteLLM_WorkflowEvent_run_id_idx;not null" json:"run_id"`
	EventType      string              `gorm:"column:event_type;not null" json:"event_type"`
	StepName       string              `gorm:"column:step_name;not null" json:"step_name"`
	SequenceNumber int                 `gorm:"column:sequence_number;uniqueIndex:LiteLLM_WorkflowEvent_run_id_sequence_number_key,priority:2;size:32;not null" json:"sequence_number"`
	Data           datatypes.JSON      `gorm:"column:data" json:"data"`
	CreatedAt      DateTime            `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	Run            *LiteLLMWorkflowRun `gorm:"foreignKey:RunID;references:RunID;belongsTo"`
}

func (LiteLLMWorkflowEvent) TableName() string {
	return "LiteLLM_WorkflowEvent"
}

func (m *LiteLLMWorkflowEvent) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.EventID == "" {
		m.EventID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMWorkflowMessage struct {
	MessageID      string              `gorm:"column:message_id;primaryKey" json:"message_id"`
	RunID          string              `gorm:"column:run_id;uniqueIndex:LiteLLM_WorkflowMessage_run_id_sequence_number_key,priority:1;index:LiteLLM_WorkflowMessage_run_id_idx;not null" json:"run_id"`
	Role           string              `gorm:"column:role;not null" json:"role"`
	Content        string              `gorm:"column:content;not null" json:"content"`
	SequenceNumber int                 `gorm:"column:sequence_number;uniqueIndex:LiteLLM_WorkflowMessage_run_id_sequence_number_key,priority:2;size:32;not null" json:"sequence_number"`
	SessionID      *string             `gorm:"column:session_id" json:"session_id"`
	CreatedAt      DateTime            `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	Run            *LiteLLMWorkflowRun `gorm:"foreignKey:RunID;references:RunID;belongsTo"`
}

func (LiteLLMWorkflowMessage) TableName() string {
	return "LiteLLM_WorkflowMessage"
}

func (m *LiteLLMWorkflowMessage) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.MessageID == "" {
		m.MessageID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMBackgroundInteractionSettlement struct {
	InteractionID     string         `gorm:"column:interaction_id;primaryKey" json:"interaction_id"`
	CustomLlmProvider string         `gorm:"column:custom_llm_provider;not null" json:"custom_llm_provider"`
	CreateContext     datatypes.JSON `gorm:"column:create_context;not null" json:"create_context"`
	CreatedAt         DateTime       `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	ClaimedAt         *DateTime      `gorm:"column:claimed_at;index:idx_background_interaction_settlement_claimed_at;type:timestamp(3)" json:"claimed_at"`
	ClaimedBy         *string        `gorm:"column:claimed_by" json:"claimed_by"`
	SettledAt         *DateTime      `gorm:"column:settled_at;index:idx_background_interaction_settlement_settled_at;type:timestamp(3)" json:"settled_at"`
	Outcome           *string        `gorm:"column:outcome" json:"outcome"`
}

func (LiteLLMBackgroundInteractionSettlement) TableName() string {
	return "LiteLLM_BackgroundInteractionSettlement"
}

func (m *LiteLLMBackgroundInteractionSettlement) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMBackgroundResponseSettlement struct {
	ResponseID string   `gorm:"column:response_id;primaryKey" json:"response_id"`
	SettledAt  DateTime `gorm:"column:settled_at;type:timestamp(3);default:CURRENT_TIMESTAMP;not null" json:"settled_at"`
}

func (LiteLLMBackgroundResponseSettlement) TableName() string {
	return "LiteLLM_BackgroundResponseSettlement"
}

func (m *LiteLLMBackgroundResponseSettlement) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.SettledAt.IsZero() {
		m.SettledAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMBackgroundResponseCreator struct {
	ResponseID         string         `gorm:"column:response_id;primaryKey" json:"response_id"`
	UpstreamURL        string         `gorm:"column:upstream_url;not null" json:"upstream_url"`
	CreateContext      datatypes.JSON `gorm:"column:create_context;not null" json:"create_context"`
	CreatedAt          DateTime       `gorm:"column:created_at;index:idx_background_response_creator_created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	PollLeaseExpiresAt *DateTime      `gorm:"column:poll_lease_expires_at;type:timestamp(3)" json:"poll_lease_expires_at"`
}

func (LiteLLMBackgroundResponseCreator) TableName() string {
	return "LiteLLM_BackgroundResponseCreator"
}

func (m *LiteLLMBackgroundResponseCreator) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMLens struct {
	ID      string              `gorm:"column:id;primaryKey" json:"id"`
	Version int                 `gorm:"column:version;size:32;default:0;not null" json:"version"`
	Data    datatypes.JSON      `gorm:"column:data;not null" json:"data"`
	DueAt   *DateTime           `gorm:"column:due_at;index:LiteLLM_Lens_due_at_idx;type:timestamp(3);default:('1970-01-01 00:00:00'::timestamp without time zone)" json:"due_at"`
	Reviews []LiteLLMLensReview `gorm:"foreignKey:LensID;constraint:LiteLLM_LensReview_lens_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
}

func (LiteLLMLens) TableName() string {
	return "LiteLLM_Lens"
}

type LiteLLMLensRun struct {
	ID        string         `gorm:"column:id;primaryKey" json:"id"`
	LensID    string         `gorm:"column:lens_id;index:LiteLLM_LensRun_lens_id_created_at_idx,priority:1;not null" json:"lens_id"`
	CreatedAt DateTime       `gorm:"column:created_at;index:LiteLLM_LensRun_lens_id_created_at_idx,priority:2;type:timestamp(3);autoCreateTime:false;not null" json:"created_at"`
	Data      datatypes.JSON `gorm:"column:data;not null" json:"data"`
}

func (LiteLLMLensRun) TableName() string {
	return "LiteLLM_LensRun"
}

type LiteLLMLensReview struct {
	LensID      string         `gorm:"column:lens_id;primaryKey" json:"lens_id"`
	CriteriaKey string         `gorm:"column:criteria_key;primaryKey" json:"criteria_key"`
	ExecutionID string         `gorm:"column:execution_id;primaryKey" json:"execution_id"`
	Data        datatypes.JSON `gorm:"column:data;not null" json:"data"`
	Lens        *LiteLLMLens   `gorm:"foreignKey:LensID;belongsTo"`
}

func (LiteLLMLensReview) TableName() string {
	return "LiteLLM_LensReview"
}

type LiteLLMLensWorker struct {
	ID        string         `gorm:"column:id;primaryKey" json:"id"`
	TokenHash string         `gorm:"column:token_hash;uniqueIndex:LiteLLM_LensWorker_token_hash_key;not null" json:"token_hash"`
	Data      datatypes.JSON `gorm:"column:data;not null" json:"data"`
}

func (LiteLLMLensWorker) TableName() string {
	return "LiteLLM_LensWorker"
}

type LiteLLMLensIngestionKey struct {
	ID   string         `gorm:"column:id;primaryKey" json:"id"`
	Data datatypes.JSON `gorm:"column:data;not null" json:"data"`
}

func (LiteLLMLensIngestionKey) TableName() string {
	return "LiteLLM_LensIngestionKey"
}

type LiteLLMLensDataset struct {
	ID        string         `gorm:"column:id;primaryKey" json:"id"`
	Revision  int            `gorm:"column:revision;primaryKey;size:32" json:"revision"`
	CreatedAt DateTime       `gorm:"column:created_at;type:timestamp(3);autoCreateTime:false;not null" json:"created_at"`
	Data      datatypes.JSON `gorm:"column:data;not null" json:"data"`
}

func (LiteLLMLensDataset) TableName() string {
	return "LiteLLM_LensDataset"
}

type LiteLLMLensSignalConfig struct {
	ID   string         `gorm:"column:id;primaryKey" json:"id"`
	Data datatypes.JSON `gorm:"column:data;not null" json:"data"`
}

func (LiteLLMLensSignalConfig) TableName() string {
	return "LiteLLM_LensSignalConfig"
}

type LiteLLMLensTraceSignal struct {
	TraceID      string         `gorm:"column:trace_id;primaryKey" json:"trace_id"`
	TraceRef     string         `gorm:"column:trace_ref;primaryKey;default:''" json:"trace_ref"`
	ConfigKey    string         `gorm:"column:config_key;not null" json:"config_key"`
	SpanCount    int            `gorm:"column:span_count;size:32;not null" json:"span_count"`
	ClaimedUntil *DateTime      `gorm:"column:claimed_until;type:timestamp(3)" json:"claimed_until"`
	ClassifiedAt *DateTime      `gorm:"column:classified_at;type:timestamp(3)" json:"classified_at"`
	Data         datatypes.JSON `gorm:"column:data;not null" json:"data"`
}

func (LiteLLMLensTraceSignal) TableName() string {
	return "LiteLLM_LensTraceSignal"
}

type LiteLLMTelemetryReport struct {
	ID          string         `gorm:"column:id;primaryKey" json:"id"`
	WindowStart float64        `gorm:"column:window_start;type:double precision;not null" json:"window_start"`
	WindowEnd   float64        `gorm:"column:window_end;index:LiteLLM_TelemetryReport_window_end_idx;type:double precision;not null" json:"window_end"`
	Report      datatypes.JSON `gorm:"column:report;not null" json:"report"`
	CreatedAt   DateTime       `gorm:"column:created_at;index:LiteLLM_TelemetryReport_created_at_idx;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
}

func (LiteLLMTelemetryReport) TableName() string {
	return "LiteLLM_TelemetryReport"
}

func (m *LiteLLMTelemetryReport) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMSpendLogDelivery struct {
	DeliveryID        string         `gorm:"column:delivery_id;primaryKey" json:"delivery_id"`
	RequestID         string         `gorm:"column:request_id;index:LiteLLM_SpendLogDelivery_request_id_idx;not null" json:"request_id"`
	State             string         `gorm:"column:state;index:LiteLLM_SpendLogDelivery_state_next_attempt_at_idx,priority:1;index:LiteLLM_SpendLogDelivery_state_applied_at_idx,priority:1;default:'pending';not null" json:"state"`
	AccountingPayload datatypes.JSON `gorm:"column:accounting_payload;not null" json:"accounting_payload"`
	IsBatch           bool           `gorm:"column:is_batch;not null" json:"is_batch"`
	Attempts          int            `gorm:"column:attempts;size:32;default:0;not null" json:"attempts"`
	NextAttemptAt     DateTime       `gorm:"column:next_attempt_at;index:LiteLLM_SpendLogDelivery_state_next_attempt_at_idx,priority:2;type:timestamp(3);default:CURRENT_TIMESTAMP;not null" json:"next_attempt_at"`
	AppliedAt         *DateTime      `gorm:"column:applied_at;index:LiteLLM_SpendLogDelivery_state_applied_at_idx,priority:2;type:timestamp(3)" json:"applied_at"`
	LastError         *string        `gorm:"column:last_error" json:"last_error"`
	CreatedAt         DateTime       `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
}

func (LiteLLMSpendLogDelivery) TableName() string {
	return "LiteLLM_SpendLogDelivery"
}

func (m *LiteLLMSpendLogDelivery) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.DeliveryID == "" {
		m.DeliveryID = uuid.NewString()
	}
	if m.NextAttemptAt.IsZero() {
		m.NextAttemptAt = DateTime{Time: now}
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMOrganizationBudgetEmail struct {
	OrganizationID string                    `gorm:"column:organization_id;primaryKey" json:"organization_id"`
	Period         string                    `gorm:"column:period;primaryKey" json:"period"`
	Percentage     string                    `gorm:"column:percentage;primaryKey" json:"percentage"`
	BudgetResetAt  *DateTime                 `gorm:"column:budget_reset_at;index:organization_budget_email_due_idx,priority:2;type:timestamp(3)" json:"budget_reset_at"`
	Spend          float64                   `gorm:"column:spend;type:double precision;not null" json:"spend"`
	MaxBudget      float64                   `gorm:"column:max_budget;type:double precision;not null" json:"max_budget"`
	Pending        ScalarList[string]        `gorm:"column:pending;type:text[]" json:"pending"`
	NextAttemptAt  *DateTime                 `gorm:"column:next_attempt_at;index:organization_budget_email_due_idx,priority:1;type:timestamp(3);default:CURRENT_TIMESTAMP" json:"next_attempt_at"`
	Attempt        int                       `gorm:"column:attempt;size:32;default:0;not null" json:"attempt"`
	Organization   *LiteLLMOrganizationTable `gorm:"foreignKey:OrganizationID;references:OrganizationID;belongsTo"`
}

func (LiteLLMOrganizationBudgetEmail) TableName() string {
	return "LiteLLM_OrganizationBudgetEmail"
}

func (m *LiteLLMOrganizationBudgetEmail) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.NextAttemptAt == nil {
		m.NextAttemptAt = &DateTime{Time: now}
	}
	return nil
}

type LiteLLMSubscriptionAccountTable struct {
	SubscriptionAccountID string   `gorm:"column:subscription_account_id;primaryKey" json:"subscription_account_id"`
	CustomLlmProvider     string   `gorm:"column:custom_llm_provider;uniqueIndex:LiteLLM_SubscriptionAccountTable_provider_account_key,priority:1;not null" json:"custom_llm_provider"`
	AccountID             string   `gorm:"column:account_id;uniqueIndex:LiteLLM_SubscriptionAccountTable_provider_account_key,priority:2;not null" json:"account_id"`
	Label                 *string  `gorm:"column:label" json:"label"`
	MonthlyFee            float64  `gorm:"column:monthly_fee;type:double precision;not null" json:"monthly_fee"`
	Currency              string   `gorm:"column:currency;not null" json:"currency"`
	BillingPeriodStart    string   `gorm:"column:billing_period_start;not null" json:"billing_period_start"`
	CreatedAt             DateTime `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	CreatedBy             string   `gorm:"column:created_by;not null" json:"created_by"`
	UpdatedAt             DateTime `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy             string   `gorm:"column:updated_by;not null" json:"updated_by"`
}

func (LiteLLMSubscriptionAccountTable) TableName() string {
	return "LiteLLM_SubscriptionAccountTable"
}

func (m *LiteLLMSubscriptionAccountTable) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.SubscriptionAccountID == "" {
		m.SubscriptionAccountID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMSubscriptionAccountTable) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMAlert struct {
	ID           int64          `gorm:"column:id;primaryKey;autoIncrement;index:LiteLLM_Alert_status_id_idx,priority:2" json:"id"`
	DetectionKey string         `gorm:"column:detection_key;uniqueIndex:LiteLLM_Alert_detection_key_key;type:varchar(64);not null" json:"detection_key"`
	Type         string         `gorm:"column:type;type:varchar(32);not null" json:"type"`
	ResourceType string         `gorm:"column:resource_type;type:varchar(16);not null" json:"resource_type"`
	ResourceID   string         `gorm:"column:resource_id;type:varchar(1024);not null" json:"resource_id"`
	Status       *string        `gorm:"column:status;index:LiteLLM_Alert_status_id_idx,priority:1;type:varchar(16);default:'open';not null" json:"status"`
	WindowStart  DateTime       `gorm:"column:window_start;type:timestamp(3);not null" json:"window_start"`
	WindowEnd    DateTime       `gorm:"column:window_end;type:timestamp(3);not null" json:"window_end"`
	Evidence     datatypes.JSON `gorm:"column:evidence;not null" json:"evidence"`
	CreatedAt    DateTime       `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt    DateTime       `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	UpdatedBy    *string        `gorm:"column:updated_by;type:varchar(1024)" json:"updated_by"`
}

func (LiteLLMAlert) TableName() string {
	return "LiteLLM_Alert"
}

func (m *LiteLLMAlert) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMAlert) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMPerformanceAlertState struct {
	Enabled     *bool     `gorm:"column:enabled;default:true;not null" json:"enabled"`
	AlertsUsed  *int      `gorm:"column:alerts_used;size:32" json:"alerts_used"`
	ID          int       `gorm:"column:id;primaryKey;autoIncrement:false;size:32" json:"id"`
	Owner       string    `gorm:"column:owner;type:varchar(32);not null" json:"owner"`
	NextRunAt   DateTime  `gorm:"column:next_run_at;type:timestamptz(3);not null" json:"next_run_at"`
	Day         *string   `gorm:"column:day;type:varchar(10)" json:"day"`
	Scope       *string   `gorm:"column:scope;type:varchar(16)" json:"scope"`
	ResumeAfter string    `gorm:"column:resume_after;type:varchar(1024);default:'';not null" json:"resume_after"`
	Wrapped     bool      `gorm:"column:wrapped;default:false;not null" json:"wrapped"`
	Checked     int       `gorm:"column:checked;size:32;default:0;not null" json:"checked"`
	Skipped     int       `gorm:"column:skipped;size:32;default:0;not null" json:"skipped"`
	StartScope  *string   `gorm:"column:start_scope;type:varchar(16)" json:"start_scope"`
	StartAfter  string    `gorm:"column:start_after;type:varchar(1024);default:'';not null" json:"start_after"`
	CompletedAt *DateTime `gorm:"column:completed_at;type:timestamp(3)" json:"completed_at"`
	UpdatedAt   DateTime  `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
}

func (LiteLLMPerformanceAlertState) TableName() string {
	return "LiteLLM_PerformanceAlertState"
}

func (m *LiteLLMPerformanceAlertState) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMPerformanceAlertState) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMChatUIConversation struct {
	ID           string                 `gorm:"column:id;primaryKey;index:LiteLLM_ChatUIConversation_owner_id_idx,priority:2" json:"id"`
	Owner        string                 `gorm:"column:owner;index:LiteLLM_ChatUIConversation_owner_id_idx,priority:1;not null" json:"owner"`
	Title        string                 `gorm:"column:title;not null" json:"title"`
	DefaultModel *string                `gorm:"column:default_model" json:"default_model"`
	A2aAgentID   *string                `gorm:"column:a2a_agent_id" json:"a2a_agent_id"`
	Pinned       bool                   `gorm:"column:pinned;default:false;not null" json:"pinned"`
	Archived     bool                   `gorm:"column:archived;default:false;not null" json:"archived"`
	Revision     int                    `gorm:"column:revision;size:32;default:0;not null" json:"revision"`
	A2aContextID *string                `gorm:"column:a2a_context_id" json:"a2a_context_id"`
	A2aTaskID    *string                `gorm:"column:a2a_task_id" json:"a2a_task_id"`
	Active       datatypes.JSON         `gorm:"column:active" json:"active"`
	CreatedAt    DateTime               `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt    DateTime               `gorm:"column:updated_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoUpdateTime:false;not null" json:"updated_at"`
	Messages     []LiteLLMChatUIMessage `gorm:"foreignKey:ConversationID;constraint:LiteLLM_ChatUIMessage_conversation_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
}

func (LiteLLMChatUIConversation) TableName() string {
	return "LiteLLM_ChatUIConversation"
}

func (m *LiteLLMChatUIConversation) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*LiteLLMChatUIConversation) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type LiteLLMChatUIMessage struct {
	ConversationID string                     `gorm:"column:conversation_id;primaryKey" json:"conversation_id"`
	Seq            int                        `gorm:"column:seq;primaryKey;size:32" json:"seq"`
	ID             string                     `gorm:"column:id;not null" json:"id"`
	Role           string                     `gorm:"column:role;not null" json:"role"`
	Parts          datatypes.JSON             `gorm:"column:parts;not null" json:"parts"`
	Model          datatypes.JSON             `gorm:"column:model" json:"model"`
	A2aAgentID     *string                    `gorm:"column:a2a_agent_id" json:"a2a_agent_id"`
	Status         string                     `gorm:"column:status;not null" json:"status"`
	CreatedAt      DateTime                   `gorm:"column:created_at;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"created_at"`
	Conversation   *LiteLLMChatUIConversation `gorm:"foreignKey:ConversationID;belongsTo"`
}

func (LiteLLMChatUIMessage) TableName() string {
	return "LiteLLM_ChatUIMessage"
}

func (m *LiteLLMChatUIMessage) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

type LiteLLMResourceDiscoverySource struct {
	SourceID          string                              `gorm:"column:source_id;primaryKey;type:uuid" json:"source_id"`
	Name              string                              `gorm:"column:name;not null" json:"name"`
	CredentialName    string                              `gorm:"column:credential_name;not null" json:"credential_name"`
	Scope             string                              `gorm:"column:scope;not null" json:"scope"`
	Provider          string                              `gorm:"column:provider;not null" json:"provider"`
	ResourceType      string                              `gorm:"column:resource_type;not null" json:"resource_type"`
	Account           *string                             `gorm:"column:account" json:"account"`
	Project           *string                             `gorm:"column:project" json:"project"`
	Region            *string                             `gorm:"column:region" json:"region"`
	ProjectNumber     *string                             `gorm:"column:project_number" json:"project_number"`
	Revision          *int64                              `gorm:"column:revision;default:1;not null" json:"revision"`
	InventoryRevision int64                               `gorm:"column:inventory_revision;default:0;not null" json:"inventory_revision"`
	IntervalSeconds   int                                 `gorm:"column:interval_seconds;size:32;not null" json:"interval_seconds"`
	Crashes           int                                 `gorm:"column:crashes;size:32;default:0;not null" json:"crashes"`
	Failures          int                                 `gorm:"column:failures;size:32;default:0;not null" json:"failures"`
	State             *string                             `gorm:"column:state;default:'active';not null" json:"state"`
	Due               DateTime                            `gorm:"column:due;type:timestamptz(6);not null" json:"due"`
	RetryAfter        *DateTime                           `gorm:"column:retry_after;type:timestamptz(6)" json:"retry_after"`
	ScanID            *string                             `gorm:"column:scan_id;type:uuid" json:"scan_id"`
	Expires           *DateTime                           `gorm:"column:expires;type:timestamptz(6)" json:"expires"`
	Attempted         *DateTime                           `gorm:"column:attempted;type:timestamptz(6)" json:"attempted"`
	SuccessfulFinish  *DateTime                           `gorm:"column:successful_finish;type:timestamptz(6)" json:"successful_finish"`
	Result            *string                             `gorm:"column:result" json:"result"`
	Error             *string                             `gorm:"column:error" json:"error"`
	Inventory         []LiteLLMResourceDiscoveryInventory `gorm:"foreignKey:SourceID;references:SourceID;constraint:LiteLLM_ResourceDiscoveryInventory_source_id_fkey,OnUpdate:CASCADE,OnDelete:RESTRICT"`
}

func (LiteLLMResourceDiscoverySource) TableName() string {
	return "LiteLLM_ResourceDiscoverySource"
}

type LiteLLMResourceDiscoveryInventory struct {
	SourceID     string                          `gorm:"column:source_id;primaryKey;index:discovery_missing,priority:1;type:uuid" json:"source_id"`
	ResourceType string                          `gorm:"column:resource_type;primaryKey;index:discovery_missing,priority:2" json:"resource_type"`
	ExternalID   string                          `gorm:"column:external_id;primaryKey" json:"external_id"`
	Name         string                          `gorm:"column:name;not null" json:"name"`
	Version      *string                         `gorm:"column:version" json:"version"`
	FirstSeen    DateTime                        `gorm:"column:first_seen;type:timestamptz(6);not null" json:"first_seen"`
	LastSeen     DateTime                        `gorm:"column:last_seen;type:timestamptz(6);not null" json:"last_seen"`
	MissingSince *DateTime                       `gorm:"column:missing_since;index:discovery_missing,priority:3;type:timestamptz(6)" json:"missing_since"`
	Source       *LiteLLMResourceDiscoverySource `gorm:"foreignKey:SourceID;references:SourceID;belongsTo"`
}

func (LiteLLMResourceDiscoveryInventory) TableName() string {
	return "LiteLLM_ResourceDiscoveryInventory"
}

type DateTime struct{ time.Time }

func (DateTime) GormDataType() string {
	return "time"
}

func (dateTime DateTime) Value() (driver.Value, error) {
	return dateTime.UTC().Truncate(time.Millisecond), nil
}

func (dateTime *DateTime) Scan(src any) error {
	read, err := readPrismaTime(src)
	dateTime.Time = read
	return err
}

var prismaTimeLayouts = []string{
	"2006-01-02T15:04:05.999999999Z07:00",
	"2006-01-02 15:04:05.999999999Z07:00",
	"2006-01-02 15:04:05.999999999Z07",
	"2006-01-02T15:04:05.999999999",
	"2006-01-02 15:04:05.999999999",
	"2006-01-02",
}

func readPrismaTime(src any) (time.Time, error) {
	switch value := src.(type) {
	case nil:
		return time.Time{}, nil
	case time.Time:
		return value.UTC().Truncate(time.Millisecond), nil
	case int64:
		return time.UnixMilli(value).UTC(), nil
	case []byte:
		return readPrismaTime(string(value))
	case string:
		if millis, err := strconv.ParseInt(value, 10, 64); err == nil {
			return time.UnixMilli(millis).UTC(), nil
		}
		for _, layout := range prismaTimeLayouts {
			if read, err := time.Parse(layout, value); err == nil {
				return read.UTC().Truncate(time.Millisecond), nil
			}
		}
		return time.Time{}, fmt.Errorf("a DateTime column held %q", value)
	}
	return time.Time{}, fmt.Errorf("a DateTime column held %T", src)
}

type ScalarList[T string | int | int64 | float64 | bool] []T

func (list ScalarList[T]) Value() (driver.Value, error) {
	items := make([]string, len(list))
	for i, item := range list {
		switch value := any(item).(type) {
		case string:
			items[i] = `"` + strings.NewReplacer(`\`, `\\`, `"`, `\"`).Replace(value) + `"`
		case int:
			items[i] = strconv.FormatInt(int64(value), 10)
		case int64:
			items[i] = strconv.FormatInt(value, 10)
		case float64:
			items[i] = strings.NewReplacer("+Inf", "Infinity", "-Inf", "-Infinity").Replace(strconv.FormatFloat(value, 'g', -1, 64))
		case bool:
			items[i] = strconv.FormatBool(value)
		}
	}
	return "{" + strings.Join(items, ",") + "}", nil
}

func (list *ScalarList[T]) Scan(src any) error {
	var text string
	switch value := src.(type) {
	case nil:
		*list = ScalarList[T]{}
		return nil
	case []byte:
		text = string(value)
	case string:
		text = value
	default:
		return fmt.Errorf("an array column held %T", src)
	}
	items, err := arrayItems(text)
	if err != nil {
		return err
	}
	read := make(ScalarList[T], len(items))
	for i, item := range items {
		var value any
		var parseErr error
		switch any(read[i]).(type) {
		case string:
			value = item
		case int:
			value, parseErr = strconv.Atoi(item)
		case int64:
			value, parseErr = strconv.ParseInt(item, 10, 64)
		case float64:
			value, parseErr = strconv.ParseFloat(item, 64)
		case bool:
			switch item {
			case "t", "true":
				value = true
			case "f", "false":
				value = false
			default:
				parseErr = fmt.Errorf("%q is not a boolean", item)
			}
		}
		if parseErr != nil {
			return fmt.Errorf("an array column held %q: %w", text, parseErr)
		}
		read[i] = value.(T)
	}
	*list = read
	return nil
}

// arrayItems splits the text form of a one-dimensional PostgreSQL array into its elements,
// unquoted. A NULL element (an unquoted NULL) is an error: a Prisma list holds none, and the
// string "NULL" is written quoted.
func arrayItems(text string) ([]string, error) {
	// An array whose lower bound is not 1 is printed with its bounds first: [0:1]={x,a}.
	if strings.HasPrefix(text, "[") {
		if eq := strings.Index(text, "="); eq >= 0 {
			text = text[eq+1:]
		}
	}
	if len(text) < 2 || text[0] != '{' || text[len(text)-1] != '}' {
		return nil, fmt.Errorf("an array column held %q", text)
	}
	body := text[1 : len(text)-1]
	items := []string{}
	if body == "" {
		return items, nil
	}
	var item strings.Builder
	quoted, escaped, wasQuoted := false, false, false
	end := func() error {
		if !wasQuoted && item.String() == "NULL" {
			return fmt.Errorf("an array column held a NULL element: %q", text)
		}
		items = append(items, item.String())
		item.Reset()
		wasQuoted = false
		return nil
	}
	// Every delimiter is ASCII, so the text is walked byte by byte and any other byte kept as it is.
	for i := 0; i < len(body); i++ {
		r := body[i]
		switch {
		case escaped:
			item.WriteByte(r)
			escaped = false
		case r == '\\':
			escaped = true
		case r == '"':
			quoted = !quoted
			wasQuoted = true
		case r == ',' && !quoted:
			if err := end(); err != nil {
				return nil, err
			}
		default:
			item.WriteByte(r)
		}
	}
	if err := end(); err != nil {
		return nil, err
	}
	return items, nil
}
