package model

import (
	"database/sql/driver"
	"fmt"
	"strconv"
	"strings"
	"time"

	"github.com/google/uuid"
	"gorm.io/datatypes"
	"gorm.io/gorm"
)

type User struct {
	ID               string            `gorm:"column:id;primaryKey" json:"id"`
	Email            string            `gorm:"column:email;uniqueIndex:users_email_key;not null" json:"email"`
	Password         *string           `gorm:"column:password" json:"password"`
	Type             string            `gorm:"column:type;not null" json:"type"`
	EmailVerified    bool              `gorm:"column:emailVerified;default:false;not null" json:"emailVerified"`
	TermsAcceptedAt  *DateTime         `gorm:"column:termsAcceptedAt;type:timestamp(3)" json:"termsAcceptedAt"`
	TermsVersion     *string           `gorm:"column:termsVersion" json:"termsVersion"`
	CreatedAt        DateTime          `gorm:"column:createdAt;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"createdAt"`
	UpdatedAt        DateTime          `gorm:"column:updatedAt;type:timestamp(3);autoUpdateTime:false;not null" json:"updatedAt"`
	Memberships      []Membership      `gorm:"foreignKey:UserID;constraint:memberships_userId_fkey,OnUpdate:CASCADE,OnDelete:RESTRICT"`
	MfaFactors       []MfaFactor       `gorm:"foreignKey:UserID;constraint:mfa_factors_userId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	MfaRecoveryCodes []MfaRecoveryCode `gorm:"foreignKey:UserID;constraint:mfa_recovery_codes_userId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	APIKeysCreated   []APIKey          `gorm:"foreignKey:CreatedByID;constraint:api_keys_createdById_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	APIKeysRevoked   []APIKey          `gorm:"foreignKey:RevokedByID;constraint:api_keys_revokedById_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	McpConnections   []McpConnection   `gorm:"foreignKey:UserID;constraint:mcp_connections_userId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
}

func (User) TableName() string {
	return "users"
}

func (m *User) BeforeCreate(tx *gorm.DB) error {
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

func (*User) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

// A second factor a user signs in with. Kept off the User row because UserService caches whole
// users in Redis, and secrets must not be copied there. One row per factor: at most one
// authenticator app, and any number of passkeys.
type MfaFactor struct {
	ID           string             `gorm:"column:id;primaryKey" json:"id"`
	UserID       string             `gorm:"column:userId;index:mfa_factors_userId_idx;not null" json:"userId"`
	Type         string             `gorm:"column:type;not null" json:"type"`
	Secret       *string            `gorm:"column:secret" json:"secret"`
	LastUsedStep *int               `gorm:"column:lastUsedStep;size:32" json:"lastUsedStep"`
	CredentialID *string            `gorm:"column:credentialId;uniqueIndex:mfa_factors_credentialId_key" json:"credentialId"`
	PublicKey    []byte             `gorm:"column:publicKey" json:"publicKey"`
	Counter      *int64             `gorm:"column:counter" json:"counter"`
	Transports   ScalarList[string] `gorm:"column:transports;type:text[]" json:"transports"`
	Name         *string            `gorm:"column:name" json:"name"`
	VerifiedAt   *DateTime          `gorm:"column:verifiedAt;type:timestamp(3)" json:"verifiedAt"`
	LastUsedAt   *DateTime          `gorm:"column:lastUsedAt;type:timestamp(3)" json:"lastUsedAt"`
	CreatedAt    DateTime           `gorm:"column:createdAt;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"createdAt"`
	User         *User              `gorm:"belongsTo"`
}

func (MfaFactor) TableName() string {
	return "mfa_factors"
}

func (m *MfaFactor) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

// Single-use codes for signing in without the second factor. Stored as an HMAC keyed with
// TWO_FACTOR_ENCRYPTION_KEY: the codes are random and high-entropy, so a fast keyed hash is safe
// and lets a submitted code be found with one indexed lookup.
type MfaRecoveryCode struct {
	ID        string    `gorm:"column:id;primaryKey" json:"id"`
	UserID    string    `gorm:"column:userId;index:mfa_recovery_codes_userId_idx;not null" json:"userId"`
	CodeHash  string    `gorm:"column:codeHash;uniqueIndex:mfa_recovery_codes_codeHash_key;not null" json:"codeHash"`
	UsedAt    *DateTime `gorm:"column:usedAt;type:timestamp(3)" json:"usedAt"`
	CreatedAt DateTime  `gorm:"column:createdAt;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"createdAt"`
	User      *User     `gorm:"belongsTo"`
}

func (MfaRecoveryCode) TableName() string {
	return "mfa_recovery_codes"
}

func (m *MfaRecoveryCode) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

type Project struct {
	ID                            string                 `gorm:"column:id;primaryKey" json:"id"`
	Name                          string                 `gorm:"column:name;not null" json:"name"`
	Public                        string                 `gorm:"column:public;uniqueIndex:projects_public_key;not null" json:"public"`
	Disabled                      bool                   `gorm:"column:disabled;default:false;not null" json:"disabled"`
	DisabledReason                *string                `gorm:"column:disabledReason" json:"disabledReason"`
	Customer                      *string                `gorm:"column:customer;uniqueIndex:projects_customer_key" json:"customer"`
	Subscription                  *string                `gorm:"column:subscription;uniqueIndex:projects_subscription_key" json:"subscription"`
	CardVerification              *string                `gorm:"column:cardVerification;index:projects_cardVerification_cardVerificationAt_idx,priority:1" json:"cardVerification"`
	CardVerificationIntent        *string                `gorm:"column:cardVerificationIntent" json:"cardVerificationIntent"`
	CardVerificationAt            *DateTime              `gorm:"column:cardVerificationAt;index:projects_cardVerification_cardVerificationAt_idx,priority:2;type:timestamp(3)" json:"cardVerificationAt"`
	CardVerificationSession       *string                `gorm:"column:cardVerificationSession" json:"cardVerificationSession"`
	CardVerificationPaymentMethod *string                `gorm:"column:cardVerificationPaymentMethod" json:"cardVerificationPaymentMethod"`
	CardVerificationFingerprint   *string                `gorm:"column:cardVerificationFingerprint" json:"cardVerificationFingerprint"`
	CardVerificationAttempts      int                    `gorm:"column:cardVerificationAttempts;size:32;default:0;not null" json:"cardVerificationAttempts"`
	BillingLimitWorkflows         *int                   `gorm:"column:billingLimitWorkflows;size:32" json:"billingLimitWorkflows"`
	BillingLimitCampaigns         *int                   `gorm:"column:billingLimitCampaigns;size:32" json:"billingLimitCampaigns"`
	BillingLimitTransactional     *int                   `gorm:"column:billingLimitTransactional;size:32" json:"billingLimitTransactional"`
	BillingLimitInbound           *int                   `gorm:"column:billingLimitInbound;size:32" json:"billingLimitInbound"`
	Tracking                      string                 `gorm:"column:tracking;default:'ENABLED';not null" json:"tracking"`
	Language                      *string                `gorm:"column:language;default:'en';not null" json:"language"`
	CreatedAt                     DateTime               `gorm:"column:createdAt;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"createdAt"`
	UpdatedAt                     DateTime               `gorm:"column:updatedAt;type:timestamp(3);autoUpdateTime:false;not null" json:"updatedAt"`
	Members                       []Membership           `gorm:"foreignKey:ProjectID;constraint:memberships_projectId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	Contacts                      []Contact              `gorm:"foreignKey:ProjectID;constraint:contacts_projectId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	Templates                     []Template             `gorm:"foreignKey:ProjectID;constraint:templates_projectId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	Segments                      []Segment              `gorm:"foreignKey:ProjectID;constraint:segments_projectId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	Workflows                     []Workflow             `gorm:"foreignKey:ProjectID;constraint:workflows_projectId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	Campaigns                     []Campaign             `gorm:"foreignKey:ProjectID;constraint:campaigns_projectId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	Emails                        []Email                `gorm:"foreignKey:ProjectID;constraint:emails_projectId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	Events                        []Event                `gorm:"foreignKey:ProjectID;constraint:events_projectId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	Domains                       []Domain               `gorm:"foreignKey:ProjectID;constraint:domains_projectId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	APIRequests                   []APIRequest           `gorm:"foreignKey:ProjectID;constraint:api_requests_projectId_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	APIKeys                       []APIKey               `gorm:"foreignKey:ProjectID;constraint:api_keys_projectId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	McpConnections                []McpConnectionProject `gorm:"foreignKey:ProjectID;constraint:mcp_connection_projects_projectId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	IdempotencyKeys               []IdempotencyKey       `gorm:"foreignKey:ProjectID;constraint:idempotency_keys_projectId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	ThrottleClaims                []ThrottleClaim        `gorm:"foreignKey:ProjectID;constraint:throttle_claims_projectId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
}

func (Project) TableName() string {
	return "projects"
}

func (m *Project) BeforeCreate(tx *gorm.DB) error {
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

func (*Project) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type Membership struct {
	UserID    string   `gorm:"column:userId;primaryKey" json:"userId"`
	ProjectID string   `gorm:"column:projectId;primaryKey" json:"projectId"`
	Role      string   `gorm:"column:role;default:'MEMBER';not null" json:"role"`
	CreatedAt DateTime `gorm:"column:createdAt;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"createdAt"`
	UpdatedAt DateTime `gorm:"column:updatedAt;type:timestamp(3);autoUpdateTime:false;not null" json:"updatedAt"`
	User      *User    `gorm:"belongsTo"`
	Project   *Project `gorm:"belongsTo"`
}

func (Membership) TableName() string {
	return "memberships"
}

func (m *Membership) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*Membership) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type Domain struct {
	ID         string         `gorm:"column:id;primaryKey" json:"id"`
	Domain     string         `gorm:"column:domain;uniqueIndex:domains_projectId_domain_key,priority:2;not null" json:"domain"`
	Verified   bool           `gorm:"column:verified;index:domains_projectId_verified_idx,priority:2;default:false;not null" json:"verified"`
	DkimTokens datatypes.JSON `gorm:"column:dkimTokens" json:"dkimTokens"`
	ProjectID  string         `gorm:"column:projectId;uniqueIndex:domains_projectId_domain_key,priority:1;index:domains_projectId_idx;index:domains_projectId_verified_idx,priority:1;not null" json:"projectId"`
	CreatedAt  DateTime       `gorm:"column:createdAt;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"createdAt"`
	UpdatedAt  DateTime       `gorm:"column:updatedAt;type:timestamp(3);autoUpdateTime:false;not null" json:"updatedAt"`
	Project    *Project       `gorm:"belongsTo"`
	APIKeys    []APIKeyDomain `gorm:"foreignKey:DomainID;constraint:api_key_domains_domainId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
}

func (Domain) TableName() string {
	return "domains"
}

func (m *Domain) BeforeCreate(tx *gorm.DB) error {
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

func (*Domain) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type Contact struct {
	ID         string         `gorm:"column:id;primaryKey" json:"id"`
	Email      string         `gorm:"column:email;uniqueIndex:contacts_projectId_email_key,priority:2;not null" json:"email"`
	Data       datatypes.JSON `gorm:"column:data;index:contacts_data_idx,type:gin,expression:\"data\" jsonb_ops" json:"data"`
	Subscribed *bool          `gorm:"column:subscribed;index:contacts_projectId_subscribed_idx,priority:2;default:true;not null" json:"subscribed"`
	// When set, `subscribed = false` is temporary rather than permanent: the snooze
	// sweep resubscribes the contact once this passes. Suppression itself is still
	// carried entirely by `subscribed`, so every send path filters snoozed contacts
	// out without knowing this column exists.
	//
	// Cleared by every other write to `subscribed` — including the bounce and
	// complaint paths, so a suppressed address can never be woken back up.
	SnoozedUntil       *DateTime           `gorm:"column:snoozedUntil;index:contacts_snoozedUntil_idx;type:timestamp(3)" json:"snoozedUntil"`
	ProjectID          string              `gorm:"column:projectId;uniqueIndex:contacts_projectId_email_key,priority:1;index:contacts_projectId_idx;index:contacts_projectId_subscribed_idx,priority:1;not null" json:"projectId"`
	CreatedAt          DateTime            `gorm:"column:createdAt;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"createdAt"`
	UpdatedAt          DateTime            `gorm:"column:updatedAt;type:timestamp(3);autoUpdateTime:false;not null" json:"updatedAt"`
	Project            *Project            `gorm:"belongsTo"`
	Emails             []Email             `gorm:"foreignKey:ContactID;constraint:emails_contactId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	WorkflowExecutions []WorkflowExecution `gorm:"foreignKey:ContactID;constraint:workflow_executions_contactId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	Events             []Event             `gorm:"foreignKey:ContactID;constraint:events_contactId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	SegmentMemberships []SegmentMembership `gorm:"foreignKey:ContactID;constraint:segment_memberships_contactId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	ThrottleClaims     []ThrottleClaim     `gorm:"foreignKey:ContactID;constraint:throttle_claims_contactId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
}

func (Contact) TableName() string {
	return "contacts"
}

func (m *Contact) BeforeCreate(tx *gorm.DB) error {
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

func (*Contact) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type Template struct {
	ID            string         `gorm:"column:id;primaryKey" json:"id"`
	Name          string         `gorm:"column:name;not null" json:"name"`
	Description   *string        `gorm:"column:description" json:"description"`
	Subject       string         `gorm:"column:subject;not null" json:"subject"`
	Body          string         `gorm:"column:body;not null" json:"body"`
	From          string         `gorm:"column:from;not null" json:"from"`
	FromName      *string        `gorm:"column:fromName" json:"fromName"`
	ReplyTo       *string        `gorm:"column:replyTo" json:"replyTo"`
	Type          string         `gorm:"column:type;index:templates_projectId_type_idx,priority:2;default:'MARKETING';not null" json:"type"`
	Tracking      *bool          `gorm:"column:tracking" json:"tracking"`
	ProjectID     string         `gorm:"column:projectId;index:templates_projectId_idx;index:templates_projectId_type_idx,priority:1;not null" json:"projectId"`
	CreatedAt     DateTime       `gorm:"column:createdAt;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"createdAt"`
	UpdatedAt     DateTime       `gorm:"column:updatedAt;type:timestamp(3);autoUpdateTime:false;not null" json:"updatedAt"`
	Project       *Project       `gorm:"belongsTo"`
	Emails        []Email        `gorm:"foreignKey:TemplateID;constraint:emails_templateId_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	WorkflowSteps []WorkflowStep `gorm:"foreignKey:TemplateID;constraint:workflow_steps_templateId_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
}

func (Template) TableName() string {
	return "templates"
}

func (m *Template) BeforeCreate(tx *gorm.DB) error {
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

func (*Template) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type Segment struct {
	ID              string              `gorm:"column:id;primaryKey" json:"id"`
	Name            string              `gorm:"column:name;not null" json:"name"`
	Description     *string             `gorm:"column:description" json:"description"`
	Type            string              `gorm:"column:type;default:'DYNAMIC';not null" json:"type"`
	Condition       datatypes.JSON      `gorm:"column:condition;index:segments_condition_idx,type:gin,expression:\"condition\" jsonb_ops" json:"condition"`
	TrackMembership bool                `gorm:"column:trackMembership;default:false;not null" json:"trackMembership"`
	MemberCount     int                 `gorm:"column:memberCount;size:32;default:0;not null" json:"memberCount"`
	ProjectID       string              `gorm:"column:projectId;index:segments_projectId_idx;not null" json:"projectId"`
	CreatedAt       DateTime            `gorm:"column:createdAt;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"createdAt"`
	UpdatedAt       DateTime            `gorm:"column:updatedAt;type:timestamp(3);autoUpdateTime:false;not null" json:"updatedAt"`
	Project         *Project            `gorm:"belongsTo"`
	Memberships     []SegmentMembership `gorm:"foreignKey:SegmentID;constraint:segment_memberships_segmentId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	Campaigns       []Campaign          `gorm:"foreignKey:SegmentID;constraint:campaigns_segmentId_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
}

func (Segment) TableName() string {
	return "segments"
}

func (m *Segment) BeforeCreate(tx *gorm.DB) error {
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

func (*Segment) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type SegmentMembership struct {
	ContactID string    `gorm:"column:contactId;primaryKey;index:segment_memberships_contactId_exitedAt_idx,priority:1" json:"contactId"`
	SegmentID string    `gorm:"column:segmentId;primaryKey;index:segment_memberships_segmentId_exitedAt_idx,priority:1" json:"segmentId"`
	EnteredAt DateTime  `gorm:"column:enteredAt;index:segment_memberships_enteredAt_idx;type:timestamp(3);default:CURRENT_TIMESTAMP;not null" json:"enteredAt"`
	ExitedAt  *DateTime `gorm:"column:exitedAt;index:segment_memberships_segmentId_exitedAt_idx,priority:2;index:segment_memberships_contactId_exitedAt_idx,priority:2;type:timestamp(3)" json:"exitedAt"`
	CreatedAt DateTime  `gorm:"column:createdAt;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"createdAt"`
	UpdatedAt DateTime  `gorm:"column:updatedAt;type:timestamp(3);autoUpdateTime:false;not null" json:"updatedAt"`
	Contact   *Contact  `gorm:"belongsTo"`
	Segment   *Segment  `gorm:"belongsTo"`
}

func (SegmentMembership) TableName() string {
	return "segment_memberships"
}

func (m *SegmentMembership) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.EnteredAt.IsZero() {
		m.EnteredAt = DateTime{Time: now}
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*SegmentMembership) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type Campaign struct {
	ID                string         `gorm:"column:id;primaryKey" json:"id"`
	Name              string         `gorm:"column:name;not null" json:"name"`
	Description       *string        `gorm:"column:description" json:"description"`
	Status            string         `gorm:"column:status;index:campaigns_projectId_status_idx,priority:2;default:'DRAFT';not null" json:"status"`
	Subject           string         `gorm:"column:subject;not null" json:"subject"`
	Body              string         `gorm:"column:body;type:text;not null" json:"body"`
	From              string         `gorm:"column:from;not null" json:"from"`
	FromName          *string        `gorm:"column:fromName" json:"fromName"`
	ReplyTo           *string        `gorm:"column:replyTo" json:"replyTo"`
	Type              string         `gorm:"column:type;default:'MARKETING';not null" json:"type"`
	Tracking          *bool          `gorm:"column:tracking" json:"tracking"`
	AudienceType      string         `gorm:"column:audienceType;default:'ALL';not null" json:"audienceType"`
	AudienceCondition datatypes.JSON `gorm:"column:audienceCondition;index:campaigns_audienceCondition_idx,type:gin,expression:\"audienceCondition\" jsonb_ops" json:"audienceCondition"`
	SegmentID         *string        `gorm:"column:segmentId;index:campaigns_segmentId_idx" json:"segmentId"`
	ScheduledFor      *DateTime      `gorm:"column:scheduledFor;index:campaigns_scheduledFor_idx;type:timestamp(3)" json:"scheduledFor"`
	// The API key that sent or scheduled the campaign; null when sent from the dashboard. No foreign
	// key: key rows are never deleted. Campaign emails carry no key of their own.
	SentByAPIKeyID    *string   `gorm:"column:sentByApiKeyId" json:"sentByApiKeyId"`
	TotalRecipients   int       `gorm:"column:totalRecipients;size:32;default:0;not null" json:"totalRecipients"`
	SentCount         int       `gorm:"column:sentCount;size:32;default:0;not null" json:"sentCount"`
	DeliveredCount    int       `gorm:"column:deliveredCount;size:32;default:0;not null" json:"deliveredCount"`
	OpenedCount       int       `gorm:"column:openedCount;size:32;default:0;not null" json:"openedCount"`
	ClickedCount      int       `gorm:"column:clickedCount;size:32;default:0;not null" json:"clickedCount"`
	BouncedCount      int       `gorm:"column:bouncedCount;size:32;default:0;not null" json:"bouncedCount"`
	ComplainedCount   int       `gorm:"column:complainedCount;size:32;default:0;not null" json:"complainedCount"`
	UnsubscribedCount int       `gorm:"column:unsubscribedCount;size:32;default:0;not null" json:"unsubscribedCount"`
	UntrackedCount    int       `gorm:"column:untrackedCount;size:32;default:0;not null" json:"untrackedCount"`
	Archived          bool      `gorm:"column:archived;index:campaigns_projectId_archived_createdAt_idx,priority:2;default:false;not null" json:"archived"`
	ProjectID         string    `gorm:"column:projectId;index:campaigns_projectId_status_idx,priority:1;index:campaigns_projectId_archived_createdAt_idx,priority:1;not null" json:"projectId"`
	SentAt            *DateTime `gorm:"column:sentAt;type:timestamp(3)" json:"sentAt"`
	CreatedAt         DateTime  `gorm:"column:createdAt;index:campaigns_projectId_archived_createdAt_idx,priority:3;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"createdAt"`
	UpdatedAt         DateTime  `gorm:"column:updatedAt;type:timestamp(3);autoUpdateTime:false;not null" json:"updatedAt"`
	Segment           *Segment  `gorm:"belongsTo"`
	Project           *Project  `gorm:"belongsTo"`
	Emails            []Email   `gorm:"foreignKey:CampaignID;constraint:emails_campaignId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
}

func (Campaign) TableName() string {
	return "campaigns"
}

func (m *Campaign) BeforeCreate(tx *gorm.DB) error {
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

func (*Campaign) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type Workflow struct {
	ID                    string              `gorm:"column:id;primaryKey" json:"id"`
	Name                  string              `gorm:"column:name;not null" json:"name"`
	Description           *string             `gorm:"column:description" json:"description"`
	Enabled               bool                `gorm:"column:enabled;index:workflows_projectId_enabled_idx,priority:2;default:false;not null" json:"enabled"`
	TriggerType           string              `gorm:"column:triggerType;not null" json:"triggerType"`
	TriggerConfig         datatypes.JSON      `gorm:"column:triggerConfig" json:"triggerConfig"`
	AllowReentry          bool                `gorm:"column:allowReentry;default:false;not null" json:"allowReentry"`
	ThrottleWindowSeconds *int                `gorm:"column:throttleWindowSeconds;size:32" json:"throttleWindowSeconds"`
	ThrottleKey           *string             `gorm:"column:throttleKey" json:"throttleKey"`
	ProjectID             string              `gorm:"column:projectId;index:workflows_projectId_idx;index:workflows_projectId_enabled_idx,priority:1;not null" json:"projectId"`
	CreatedAt             DateTime            `gorm:"column:createdAt;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"createdAt"`
	UpdatedAt             DateTime            `gorm:"column:updatedAt;type:timestamp(3);autoUpdateTime:false;not null" json:"updatedAt"`
	Project               *Project            `gorm:"belongsTo"`
	Steps                 []WorkflowStep      `gorm:"foreignKey:WorkflowID;constraint:workflow_steps_workflowId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	Executions            []WorkflowExecution `gorm:"foreignKey:WorkflowID;constraint:workflow_executions_workflowId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	ThrottleClaims        []ThrottleClaim     `gorm:"foreignKey:WorkflowID;constraint:throttle_claims_workflowId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
}

func (Workflow) TableName() string {
	return "workflows"
}

func (m *Workflow) BeforeCreate(tx *gorm.DB) error {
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

func (*Workflow) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type WorkflowStep struct {
	ID                        string                  `gorm:"column:id;primaryKey" json:"id"`
	Type                      string                  `gorm:"column:type;not null" json:"type"`
	Name                      string                  `gorm:"column:name;not null" json:"name"`
	Position                  datatypes.JSON          `gorm:"column:position;not null" json:"position"`
	Config                    datatypes.JSON          `gorm:"column:config;not null" json:"config"`
	WorkflowID                string                  `gorm:"column:workflowId;index:workflow_steps_workflowId_idx;not null" json:"workflowId"`
	TemplateID                *string                 `gorm:"column:templateId;index:workflow_steps_templateId_idx" json:"templateId"`
	CreatedAt                 DateTime                `gorm:"column:createdAt;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"createdAt"`
	UpdatedAt                 DateTime                `gorm:"column:updatedAt;type:timestamp(3);autoUpdateTime:false;not null" json:"updatedAt"`
	Workflow                  *Workflow               `gorm:"belongsTo"`
	Template                  *Template               `gorm:"belongsTo"`
	OutgoingTransitions       []WorkflowTransition    `gorm:"foreignKey:FromStepID;constraint:workflow_transitions_fromStepId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	IncomingTransitions       []WorkflowTransition    `gorm:"foreignKey:ToStepID;constraint:workflow_transitions_toStepId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	Executions                []WorkflowStepExecution `gorm:"foreignKey:StepID;constraint:workflow_step_executions_stepId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	CurrentWorkflowExecutions []WorkflowExecution     `gorm:"foreignKey:CurrentStepID;constraint:workflow_executions_currentStepId_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
}

func (WorkflowStep) TableName() string {
	return "workflow_steps"
}

func (m *WorkflowStep) BeforeCreate(tx *gorm.DB) error {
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

func (*WorkflowStep) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type WorkflowTransition struct {
	ID         string         `gorm:"column:id;primaryKey" json:"id"`
	FromStepID string         `gorm:"column:fromStepId;index:workflow_transitions_fromStepId_idx;not null" json:"fromStepId"`
	ToStepID   string         `gorm:"column:toStepId;index:workflow_transitions_toStepId_idx;not null" json:"toStepId"`
	Condition  datatypes.JSON `gorm:"column:condition" json:"condition"`
	Priority   int            `gorm:"column:priority;size:32;default:0;not null" json:"priority"`
	CreatedAt  DateTime       `gorm:"column:createdAt;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"createdAt"`
	UpdatedAt  DateTime       `gorm:"column:updatedAt;type:timestamp(3);autoUpdateTime:false;not null" json:"updatedAt"`
	FromStep   *WorkflowStep  `gorm:"foreignKey:FromStepID;belongsTo"`
	ToStep     *WorkflowStep  `gorm:"foreignKey:ToStepID;belongsTo"`
}

func (WorkflowTransition) TableName() string {
	return "workflow_transitions"
}

func (m *WorkflowTransition) BeforeCreate(tx *gorm.DB) error {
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

func (*WorkflowTransition) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type WorkflowExecution struct {
	ID             string                  `gorm:"column:id;primaryKey" json:"id"`
	WorkflowID     string                  `gorm:"column:workflowId;index:workflow_executions_workflowId_contactId_idx,priority:1;index:workflow_executions_workflowId_status_idx,priority:1;not null" json:"workflowId"`
	ContactID      string                  `gorm:"column:contactId;index:workflow_executions_workflowId_contactId_idx,priority:2;index:workflow_executions_contactId_status_idx,priority:1;not null" json:"contactId"`
	Status         string                  `gorm:"column:status;index:workflow_executions_workflowId_status_idx,priority:2;index:workflow_executions_contactId_status_idx,priority:2;index:workflow_executions_status_currentStepId_idx,priority:1;default:'RUNNING';not null" json:"status"`
	CurrentStepID  *string                 `gorm:"column:currentStepId;index:workflow_executions_status_currentStepId_idx,priority:2" json:"currentStepId"`
	ExitReason     *string                 `gorm:"column:exitReason" json:"exitReason"`
	Context        datatypes.JSON          `gorm:"column:context" json:"context"`
	StartedAt      DateTime                `gorm:"column:startedAt;type:timestamp(3);default:CURRENT_TIMESTAMP;not null" json:"startedAt"`
	CompletedAt    *DateTime               `gorm:"column:completedAt;type:timestamp(3)" json:"completedAt"`
	CreatedAt      DateTime                `gorm:"column:createdAt;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"createdAt"`
	UpdatedAt      DateTime                `gorm:"column:updatedAt;type:timestamp(3);autoUpdateTime:false;not null" json:"updatedAt"`
	Workflow       *Workflow               `gorm:"belongsTo"`
	Contact        *Contact                `gorm:"belongsTo"`
	CurrentStep    *WorkflowStep           `gorm:"foreignKey:CurrentStepID;belongsTo"`
	StepExecutions []WorkflowStepExecution `gorm:"foreignKey:ExecutionID;constraint:workflow_step_executions_executionId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	Emails         []Email                 `gorm:"foreignKey:WorkflowExecutionID;constraint:emails_workflowExecutionId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
}

func (WorkflowExecution) TableName() string {
	return "workflow_executions"
}

func (m *WorkflowExecution) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.StartedAt.IsZero() {
		m.StartedAt = DateTime{Time: now}
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*WorkflowExecution) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type WorkflowStepExecution struct {
	ID           string             `gorm:"column:id;primaryKey" json:"id"`
	ExecutionID  string             `gorm:"column:executionId;index:workflow_step_executions_executionId_status_idx,priority:1;not null" json:"executionId"`
	StepID       string             `gorm:"column:stepId;index:workflow_step_executions_stepId_idx;not null" json:"stepId"`
	Status       string             `gorm:"column:status;index:workflow_step_executions_executionId_status_idx,priority:2;index:workflow_step_executions_status_scheduledFor_idx,priority:1;default:'PENDING';not null" json:"status"`
	ScheduledFor *DateTime          `gorm:"column:scheduledFor;index:workflow_step_executions_status_scheduledFor_idx,priority:2;index:workflow_step_executions_scheduledFor_idx;type:timestamp(3)" json:"scheduledFor"`
	ExecuteAfter *DateTime          `gorm:"column:executeAfter;type:timestamp(3)" json:"executeAfter"`
	Output       datatypes.JSON     `gorm:"column:output" json:"output"`
	Error        *string            `gorm:"column:error" json:"error"`
	StartedAt    *DateTime          `gorm:"column:startedAt;type:timestamp(3)" json:"startedAt"`
	CompletedAt  *DateTime          `gorm:"column:completedAt;type:timestamp(3)" json:"completedAt"`
	CreatedAt    DateTime           `gorm:"column:createdAt;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"createdAt"`
	UpdatedAt    DateTime           `gorm:"column:updatedAt;type:timestamp(3);autoUpdateTime:false;not null" json:"updatedAt"`
	Execution    *WorkflowExecution `gorm:"foreignKey:ExecutionID;belongsTo"`
	Step         *WorkflowStep      `gorm:"foreignKey:StepID;belongsTo"`
	Emails       []Email            `gorm:"foreignKey:WorkflowStepExecutionID;constraint:emails_workflowStepExecutionId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
}

func (WorkflowStepExecution) TableName() string {
	return "workflow_step_executions"
}

func (m *WorkflowStepExecution) BeforeCreate(tx *gorm.DB) error {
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

func (*WorkflowStepExecution) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type Email struct {
	ID                      string         `gorm:"column:id;primaryKey" json:"id"`
	ContactID               string         `gorm:"column:contactId;index:emails_projectId_contactId_idx,priority:2;index:emails_contactId_idx;index:emails_contactId_openedAt_idx,priority:1;index:emails_contactId_clickedAt_idx,priority:1;index:emails_contactId_bouncedAt_idx,priority:1;index:emails_contactId_complainedAt_idx,priority:1;not null" json:"contactId"`
	ToName                  *string        `gorm:"column:toName" json:"toName"`
	Subject                 string         `gorm:"column:subject;not null" json:"subject"`
	Body                    string         `gorm:"column:body;not null" json:"body"`
	From                    string         `gorm:"column:from;not null" json:"from"`
	FromName                *string        `gorm:"column:fromName" json:"fromName"`
	ReplyTo                 *string        `gorm:"column:replyTo" json:"replyTo"`
	Headers                 datatypes.JSON `gorm:"column:headers" json:"headers"`
	Attachments             datatypes.JSON `gorm:"column:attachments" json:"attachments"`
	MessageID               *string        `gorm:"column:messageId;uniqueIndex:emails_messageId_key" json:"messageId"`
	SourceType              string         `gorm:"column:sourceType;index:emails_projectId_sourceType_createdAt_idx,priority:2;not null" json:"sourceType"`
	TemplateID              *string        `gorm:"column:templateId" json:"templateId"`
	CampaignID              *string        `gorm:"column:campaignId;index:emails_campaignId_idx;index:emails_campaignId_status_idx,priority:1" json:"campaignId"`
	WorkflowExecutionID     *string        `gorm:"column:workflowExecutionId;index:emails_workflowExecutionId_idx" json:"workflowExecutionId"`
	WorkflowStepExecutionID *string        `gorm:"column:workflowStepExecutionId;index:emails_workflowStepExecutionId_idx" json:"workflowStepExecutionId"`
	// The `tracking` field of the `POST /v1/send` call that created this email. Null leaves the
	// decision to the template (or campaign), then the project's TrackingMode.
	TrackingOverride *bool `gorm:"column:trackingOverride" json:"trackingOverride"`
	// Whether this email went out with open and click tracking, stamped when SES accepts it, so
	// later setting changes do not rewrite history. Null until it is sent, and for emails sent
	// before this was recorded; reports count those as tracked.
	Tracked *bool  `gorm:"column:tracked" json:"tracked"`
	Status  string `gorm:"column:status;index:emails_campaignId_status_idx,priority:2;index:emails_status_idx;default:'PENDING';not null" json:"status"`
	// When a transactional email sent with `delivery.at` is due. Only meaningful while the
	// status is SCHEDULED; the delayed queue job is the timer and the scheduled-email sweep
	// re-queues any row still SCHEDULED past this time. The partial index on SCHEDULED rows
	// is built by the background index builder, not a migration (see background-index-builder.ts).
	ScheduledFor *DateTime `gorm:"column:scheduledFor;type:timestamp(3)" json:"scheduledFor"`
	SentAt       *DateTime `gorm:"column:sentAt;type:timestamp(3)" json:"sentAt"`
	DeliveredAt  *DateTime `gorm:"column:deliveredAt;type:timestamp(3)" json:"deliveredAt"`
	OpenedAt     *DateTime `gorm:"column:openedAt;index:emails_contactId_openedAt_idx,priority:2;type:timestamp(3)" json:"openedAt"`
	ClickedAt    *DateTime `gorm:"column:clickedAt;index:emails_contactId_clickedAt_idx,priority:2;type:timestamp(3)" json:"clickedAt"`
	BouncedAt    *DateTime `gorm:"column:bouncedAt;index:emails_contactId_bouncedAt_idx,priority:2;type:timestamp(3)" json:"bouncedAt"`
	ComplainedAt *DateTime `gorm:"column:complainedAt;index:emails_contactId_complainedAt_idx,priority:2;type:timestamp(3)" json:"complainedAt"`
	// When the recipient opted out from this email (unsubscribe or snooze). Only set for
	// opt-outs attributed to a campaign email and counted in `Campaign.unsubscribedCount`,
	// in the same transaction, so the stamped rows are the list behind that figure. Indexed
	// by a partial index built in the background (see background-index-builder.ts).
	UnsubscribedAt *DateTime `gorm:"column:unsubscribedAt;type:timestamp(3)" json:"unsubscribedAt"`
	Opens          int       `gorm:"column:opens;size:32;default:0;not null" json:"opens"`
	Clicks         int       `gorm:"column:clicks;size:32;default:0;not null" json:"clicks"`
	// The address handed to SES belonged to the mailbox simulator
	// (`@simulator.amazonses.com`), stamped at send time from the address actually used --
	// which is the recipient override when one is set, not necessarily `contact.email`.
	//
	// AWS itself excludes simulator mail from bounce rates, complaint rates, sending quotas
	// and reputation metrics, so Plunk's security rates exclude it from both the numerator
	// and the denominator. The events themselves are untouched: the webhook fires, the
	// activity feed shows the bounce, the contact is still suppressed.
	Simulated bool    `gorm:"column:simulated;default:false;not null" json:"simulated"`
	Error     *string `gorm:"column:error" json:"error"`
	// The API key behind a transactional send (`/v1/send` or SMTP). No foreign key: key rows are
	// never deleted. Not indexed yet.
	APIKeyID              *string                `gorm:"column:apiKeyId" json:"apiKeyId"`
	ProjectID             string                 `gorm:"column:projectId;index:emails_projectId_contactId_idx,priority:1;index:emails_projectId_sourceType_createdAt_idx,priority:1;not null" json:"projectId"`
	CreatedAt             DateTime               `gorm:"column:createdAt;index:emails_createdAt_idx;index:emails_projectId_sourceType_createdAt_idx,priority:3;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"createdAt"`
	UpdatedAt             DateTime               `gorm:"column:updatedAt;type:timestamp(3);autoUpdateTime:false;not null" json:"updatedAt"`
	Contact               *Contact               `gorm:"belongsTo"`
	Template              *Template              `gorm:"belongsTo"`
	Campaign              *Campaign              `gorm:"belongsTo"`
	WorkflowExecution     *WorkflowExecution     `gorm:"belongsTo"`
	WorkflowStepExecution *WorkflowStepExecution `gorm:"belongsTo"`
	Project               *Project               `gorm:"belongsTo"`
	Events                []Event                `gorm:"foreignKey:EmailID;constraint:events_emailId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
}

func (Email) TableName() string {
	return "emails"
}

func (m *Email) BeforeCreate(tx *gorm.DB) error {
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

func (*Email) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type Event struct {
	ID        string         `gorm:"column:id;primaryKey" json:"id"`
	Name      string         `gorm:"column:name;index:events_projectId_name_idx,priority:2;index:events_projectId_contactId_name_createdAt_idx,priority:3;index:events_contactId_name_createdAt_idx,priority:2;index:events_projectId_name_createdAt_idx,priority:2;not null" json:"name"`
	Data      datatypes.JSON `gorm:"column:data;index:events_data_idx,type:gin,expression:\"data\" jsonb_ops" json:"data"`
	ProjectID string         `gorm:"column:projectId;index:events_projectId_name_idx,priority:1;index:events_projectId_contactId_name_createdAt_idx,priority:1;index:events_projectId_name_createdAt_idx,priority:1;not null" json:"projectId"`
	ContactID *string        `gorm:"column:contactId;index:events_contactId_idx;index:events_projectId_contactId_name_createdAt_idx,priority:2;index:events_contactId_name_createdAt_idx,priority:1;index:events_contactId_createdAt_idx,priority:1" json:"contactId"`
	EmailID   *string        `gorm:"column:emailId;index:events_emailId_idx" json:"emailId"`
	CreatedAt DateTime       `gorm:"column:createdAt;index:events_createdAt_idx;index:events_projectId_contactId_name_createdAt_idx,priority:4;index:events_contactId_name_createdAt_idx,priority:3;index:events_projectId_name_createdAt_idx,priority:3;index:events_contactId_createdAt_idx,priority:2;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"createdAt"`
	Project   *Project       `gorm:"belongsTo"`
	Contact   *Contact       `gorm:"belongsTo"`
	Email     *Email         `gorm:"belongsTo"`
}

func (Event) TableName() string {
	return "events"
}

func (m *Event) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

type IdempotencyKey struct {
	ID         string   `gorm:"column:id;primaryKey" json:"id"`
	Key        string   `gorm:"column:key;uniqueIndex:idempotency_keys_projectId_key_key,priority:2;not null" json:"key"`
	ProjectID  string   `gorm:"column:projectId;uniqueIndex:idempotency_keys_projectId_key_key,priority:1;not null" json:"projectId"`
	Method     string   `gorm:"column:method;not null" json:"method"`
	Path       string   `gorm:"column:path;not null" json:"path"`
	StatusCode *int     `gorm:"column:statusCode;size:32" json:"statusCode"`
	CreatedAt  DateTime `gorm:"column:createdAt;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"createdAt"`
	ExpiresAt  DateTime `gorm:"column:expiresAt;index:idempotency_keys_expiresAt_idx;type:timestamp(3);not null" json:"expiresAt"`
	Project    *Project `gorm:"belongsTo"`
}

func (IdempotencyKey) TableName() string {
	return "idempotency_keys"
}

func (m *IdempotencyKey) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

// One transactional notification held for one recipient (or for the whole project) by a
// send with `delivery.throttle`. While it is held, the same notification is not sent again.
//
// The claim is taken by inserting (or taking over an expired) row, so the unique constraint
// decides the race between concurrent sends, like `IdempotencyKey`. It is held from the
// moment the send is accepted, re-anchored to the real send time once SES has the message,
// and released when the email never gets there (cancelled, or failed before sending).
type ThrottleClaim struct {
	ID            string    `gorm:"column:id;primaryKey" json:"id"`
	ProjectID     string    `gorm:"column:projectId;uniqueIndex:throttle_claims_projectId_key_recipientKey_key,priority:1;not null" json:"projectId"`
	Key           string    `gorm:"column:key;uniqueIndex:throttle_claims_projectId_key_recipientKey_key,priority:2;not null" json:"key"`
	RecipientKey  string    `gorm:"column:recipientKey;uniqueIndex:throttle_claims_projectId_key_recipientKey_key,priority:3;not null" json:"recipientKey"`
	ContactID     *string   `gorm:"column:contactId;index:throttle_claims_contactId_idx" json:"contactId"`
	EmailID       *string   `gorm:"column:emailId;index:throttle_claims_emailId_idx" json:"emailId"`
	WorkflowID    *string   `gorm:"column:workflowId;index:throttle_claims_workflowId_idx" json:"workflowId"`
	WindowSeconds *int      `gorm:"column:windowSeconds;size:32" json:"windowSeconds"`
	ExpiresAt     *DateTime `gorm:"column:expiresAt;index:throttle_claims_expiresAt_idx;type:timestamp(3)" json:"expiresAt"`
	CreatedAt     DateTime  `gorm:"column:createdAt;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"createdAt"`
	UpdatedAt     DateTime  `gorm:"column:updatedAt;type:timestamp(3);autoUpdateTime:false;not null" json:"updatedAt"`
	Project       *Project  `gorm:"belongsTo"`
	Contact       *Contact  `gorm:"belongsTo"`
	Workflow      *Workflow `gorm:"belongsTo"`
}

func (ThrottleClaim) TableName() string {
	return "throttle_claims"
}

func (m *ThrottleClaim) BeforeCreate(tx *gorm.DB) error {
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

func (*ThrottleClaim) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

// A secret API key. Only the sha256 of the key is stored; the key itself is shown once. Rows are
// never deleted: revoked keys keep who revoked them and why, and requests and emails point here.
type APIKey struct {
	ID        string `gorm:"column:id;primaryKey" json:"id"`
	ProjectID string `gorm:"column:projectId;index:api_keys_projectId_revokedAt_idx,priority:1;not null" json:"projectId"`
	Name      string `gorm:"column:name;not null" json:"name"`
	Hash      string `gorm:"column:hash;uniqueIndex:api_keys_hash_key;not null" json:"hash"`
	LastFour  string `gorm:"column:lastFour;not null" json:"lastFour"`
	Format    string `gorm:"column:format;not null" json:"format"`
	// fullAccess ignores `permissions` and includes future resources. Otherwise `permissions` maps
	// resource -> "read" | "write"; a missing resource means no access.
	FullAccess  *bool          `gorm:"column:fullAccess;default:true;not null" json:"fullAccess"`
	Permissions datatypes.JSON `gorm:"column:permissions;default:'{}';not null" json:"permissions"`
	// A separate flag so deleting the last allowed domain blocks the key instead of opening it up
	DomainRestricted bool      `gorm:"column:domainRestricted;default:false;not null" json:"domainRestricted"`
	ExpiresAt        *DateTime `gorm:"column:expiresAt;index:api_keys_expiresAt_idx;type:timestamp(3)" json:"expiresAt"`
	ExpiryWarnedAt   *DateTime `gorm:"column:expiryWarnedAt;type:timestamp(3)" json:"expiryWarnedAt"`
	CreatedAt        DateTime  `gorm:"column:createdAt;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"createdAt"`
	CreatedByID      *string   `gorm:"column:createdById" json:"createdById"`
	CreatedByEmail   *string   `gorm:"column:createdByEmail" json:"createdByEmail"`
	LastUsedAt       *DateTime `gorm:"column:lastUsedAt;type:timestamp(3)" json:"lastUsedAt"`
	RevokedAt        *DateTime `gorm:"column:revokedAt;index:api_keys_projectId_revokedAt_idx,priority:2;type:timestamp(3)" json:"revokedAt"`
	RevokedByID      *string   `gorm:"column:revokedById" json:"revokedById"`
	RevokedByEmail   *string   `gorm:"column:revokedByEmail" json:"revokedByEmail"`
	RevokeReason     *string   `gorm:"column:revokeReason" json:"revokeReason"`
	// Set on the old key when it is rolled
	ReplacedByID *string        `gorm:"column:replacedById;uniqueIndex:api_keys_replacedById_key" json:"replacedById"`
	UpdatedAt    DateTime       `gorm:"column:updatedAt;type:timestamp(3);autoUpdateTime:false;not null" json:"updatedAt"`
	Project      *Project       `gorm:"belongsTo"`
	CreatedBy    *User          `gorm:"foreignKey:CreatedByID;belongsTo"`
	RevokedBy    *User          `gorm:"foreignKey:RevokedByID;belongsTo"`
	ReplacedBy   *APIKey        `gorm:"foreignKey:ReplacedByID;belongsTo"`
	Domains      []APIKeyDomain `gorm:"foreignKey:APIKeyID;constraint:api_key_domains_apiKeyId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	// A 1:1 onto APIKey itself: GORM would read *APIKey as belongs-to on the same key, so this is a slice of at most one.
	Replaces []APIKey `gorm:"foreignKey:ReplacedByID;constraint:api_keys_replacedById_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
}

func (APIKey) TableName() string {
	return "api_keys"
}

func (m *APIKey) BeforeCreate(tx *gorm.DB) error {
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

func (*APIKey) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type APIKeyDomain struct {
	APIKeyID string  `gorm:"column:apiKeyId;primaryKey" json:"apiKeyId"`
	DomainID string  `gorm:"column:domainId;primaryKey;index:api_key_domains_domainId_idx" json:"domainId"`
	APIKey   *APIKey `gorm:"belongsTo"`
	Domain   *Domain `gorm:"belongsTo"`
}

func (APIKeyDomain) TableName() string {
	return "api_key_domains"
}

// What the OAuth server behind the hosted MCP endpoint stores: clients, grants, codes and tokens.
// `id` is "<model>:<sha256 of the token or id>", so a copy of this table contains no usable token.
type OauthRecord struct {
	ID         string         `gorm:"column:id;primaryKey" json:"id"`
	Model      string         `gorm:"column:model;not null" json:"model"`
	Payload    datatypes.JSON `gorm:"column:payload;not null" json:"payload"`
	GrantID    *string        `gorm:"column:grantId;index:oauth_records_grantId_idx" json:"grantId"`
	ExpiresAt  *DateTime      `gorm:"column:expiresAt;index:oauth_records_expiresAt_idx;type:timestamp(3)" json:"expiresAt"`
	ConsumedAt *DateTime      `gorm:"column:consumedAt;type:timestamp(3)" json:"consumedAt"`
	CreatedAt  DateTime       `gorm:"column:createdAt;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"createdAt"`
}

func (OauthRecord) TableName() string {
	return "oauth_records"
}

func (m *OauthRecord) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

// An AI app a user signed in to Plunk from, and what they allowed it to do. Their own role in each
// project still applies on top, and is checked on every request.
type McpConnection struct {
	ID         string `gorm:"column:id;primaryKey" json:"id"`
	GrantID    string `gorm:"column:grantId;uniqueIndex:mcp_connections_grantId_key;not null" json:"grantId"`
	UserID     string `gorm:"column:userId;index:mcp_connections_userId_revokedAt_idx,priority:1;not null" json:"userId"`
	ClientID   string `gorm:"column:clientId;index:mcp_connections_clientId_idx;not null" json:"clientId"`
	ClientName string `gorm:"column:clientName;not null" json:"clientName"`
	// allProjects includes projects the user joins or creates later. Otherwise only `projects`.
	AllProjects       bool                   `gorm:"column:allProjects;default:false;not null" json:"allProjects"`
	ReadOnly          bool                   `gorm:"column:readOnly;default:false;not null" json:"readOnly"`
	CanCreateProjects bool                   `gorm:"column:canCreateProjects;default:false;not null" json:"canCreateProjects"`
	CreatedAt         DateTime               `gorm:"column:createdAt;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"createdAt"`
	LastUsedAt        *DateTime              `gorm:"column:lastUsedAt;type:timestamp(3)" json:"lastUsedAt"`
	RevokedAt         *DateTime              `gorm:"column:revokedAt;index:mcp_connections_userId_revokedAt_idx,priority:2;type:timestamp(3)" json:"revokedAt"`
	User              *User                  `gorm:"belongsTo"`
	Projects          []McpConnectionProject `gorm:"foreignKey:ConnectionID;constraint:mcp_connection_projects_connectionId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
}

func (McpConnection) TableName() string {
	return "mcp_connections"
}

func (m *McpConnection) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ID == "" {
		m.ID = uuid.NewString()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

type McpConnectionProject struct {
	ConnectionID string         `gorm:"column:connectionId;primaryKey" json:"connectionId"`
	ProjectID    string         `gorm:"column:projectId;primaryKey;index:mcp_connection_projects_projectId_idx" json:"projectId"`
	Connection   *McpConnection `gorm:"foreignKey:ConnectionID;belongsTo"`
	Project      *Project       `gorm:"belongsTo"`
}

func (McpConnectionProject) TableName() string {
	return "mcp_connection_projects"
}

type APIRequest struct {
	ID         string  `gorm:"column:id;primaryKey" json:"id"`
	Method     string  `gorm:"column:method;not null" json:"method"`
	Path       string  `gorm:"column:path;index:api_requests_path_createdAt_idx,priority:1;not null" json:"path"`
	StatusCode int     `gorm:"column:statusCode;index:api_requests_statusCode_createdAt_idx,priority:1;index:api_requests_projectId_statusCode_createdAt_idx,priority:2;size:32;not null" json:"statusCode"`
	Duration   int     `gorm:"column:duration;size:32;not null" json:"duration"`
	ProjectID  *string `gorm:"column:projectId;index:api_requests_projectId_createdAt_idx,priority:1;index:api_requests_projectId_statusCode_createdAt_idx,priority:1" json:"projectId"`
	UserID     *string `gorm:"column:userId;index:api_requests_userId_createdAt_idx,priority:1" json:"userId"`
	AuthType   *string `gorm:"column:authType" json:"authType"`
	// Secret key that made the request. No foreign key: key rows are never deleted. Its index
	// (apiKeyId, createdAt DESC) is built by the background index builder.
	APIKeyID *string `gorm:"column:apiKeyId" json:"apiKeyId"`
	// AI app connection that made the request. No foreign key, like apiKeyId.
	McpConnectionID *string  `gorm:"column:mcpConnectionId" json:"mcpConnectionId"`
	IP              *string  `gorm:"column:ip" json:"ip"`
	UserAgent       *string  `gorm:"column:userAgent" json:"userAgent"`
	ErrorCode       *string  `gorm:"column:errorCode" json:"errorCode"`
	ErrorMessage    *string  `gorm:"column:errorMessage" json:"errorMessage"`
	RequestSize     *int     `gorm:"column:requestSize;size:32" json:"requestSize"`
	ResponseSize    *int     `gorm:"column:responseSize;size:32" json:"responseSize"`
	CreatedAt       DateTime `gorm:"column:createdAt;index:api_requests_projectId_createdAt_idx,priority:2,sort:desc;index:api_requests_userId_createdAt_idx,priority:2,sort:desc;index:api_requests_statusCode_createdAt_idx,priority:2,sort:desc;index:api_requests_path_createdAt_idx,priority:2,sort:desc;index:api_requests_createdAt_idx,sort:desc;index:api_requests_projectId_statusCode_createdAt_idx,priority:3,sort:desc;type:timestamp(3);default:CURRENT_TIMESTAMP;autoCreateTime:false;not null" json:"createdAt"`
	Project         *Project `gorm:"belongsTo"`
}

func (APIRequest) TableName() string {
	return "api_requests"
}

func (m *APIRequest) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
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
