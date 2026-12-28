package model

import (
	"database/sql/driver"
	"fmt"
	"strconv"
	"time"

	"gorm.io/gorm"
)

type APIKeys struct {
	ID            int      `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	Name          *string  `gorm:"column:name" json:"name"`
	Secret        *string  `gorm:"column:secret;uniqueIndex:api_keys_secret_key" json:"secret"`
	Scope         *string  `gorm:"column:scope" json:"scope"`
	ScopeConfig   *string  `gorm:"column:scopeConfig" json:"scopeConfig"`
	CreatedBy     *int     `gorm:"column:createdBy;size:32" json:"createdBy"`
	CreatedAt     DateTime `gorm:"column:createdAt;autoCreateTime:false;not null" json:"createdAt"`
	LastUpdatedAt DateTime `gorm:"column:lastUpdatedAt;not null" json:"lastUpdatedAt"`
}

func (APIKeys) TableName() string {
	return "api_keys"
}

func (m *APIKeys) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.LastUpdatedAt.IsZero() {
		m.LastUpdatedAt = DateTime{Time: now}
	}
	return nil
}

type WorkspaceDocuments struct {
	ID                 int                 `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	DocID              string              `gorm:"column:docId;uniqueIndex:workspace_documents_docId_key;not null" json:"docId"`
	Filename           string              `gorm:"column:filename;not null" json:"filename"`
	Docpath            string              `gorm:"column:docpath;index:workspace_documents_docpath_idx;not null" json:"docpath"`
	WorkspaceID        int                 `gorm:"column:workspaceId;index:workspace_documents_workspaceId_idx;size:32;not null" json:"workspaceId"`
	Metadata           *string             `gorm:"column:metadata" json:"metadata"`
	Pinned             *bool               `gorm:"column:pinned;default:false" json:"pinned"`
	Watched            *bool               `gorm:"column:watched;default:false" json:"watched"`
	CreatedAt          DateTime            `gorm:"column:createdAt;autoCreateTime:false;not null" json:"createdAt"`
	LastUpdatedAt      DateTime            `gorm:"column:lastUpdatedAt;not null" json:"lastUpdatedAt"`
	Workspace          *Workspaces         `gorm:"foreignKey:WorkspaceID;belongsTo"`
	DocumentSyncQueues *DocumentSyncQueues `gorm:"foreignKey:WorkspaceDocID;constraint:document_sync_queues_workspaceDocId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
}

func (WorkspaceDocuments) TableName() string {
	return "workspace_documents"
}

func (m *WorkspaceDocuments) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.LastUpdatedAt.IsZero() {
		m.LastUpdatedAt = DateTime{Time: now}
	}
	return nil
}

type Invites struct {
	ID            int      `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	Code          string   `gorm:"column:code;uniqueIndex:invites_code_key;not null" json:"code"`
	Status        *string  `gorm:"column:status;default:'pending';not null" json:"status"`
	ClaimedBy     *int     `gorm:"column:claimedBy;size:32" json:"claimedBy"`
	WorkspaceIds  *string  `gorm:"column:workspaceIds" json:"workspaceIds"`
	Role          *string  `gorm:"column:role" json:"role"`
	CreatedAt     DateTime `gorm:"column:createdAt;autoCreateTime:false;not null" json:"createdAt"`
	CreatedBy     int      `gorm:"column:createdBy;size:32;not null" json:"createdBy"`
	LastUpdatedAt DateTime `gorm:"column:lastUpdatedAt;not null" json:"lastUpdatedAt"`
}

func (Invites) TableName() string {
	return "invites"
}

func (m *Invites) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.LastUpdatedAt.IsZero() {
		m.LastUpdatedAt = DateTime{Time: now}
	}
	return nil
}

type Roles struct {
	ID            int      `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	Name          string   `gorm:"column:name;uniqueIndex:roles_name_key;not null" json:"name"`
	Label         string   `gorm:"column:label;not null" json:"label"`
	Permissions   *string  `gorm:"column:permissions;default:'[]';not null" json:"permissions"`
	CreatedAt     DateTime `gorm:"column:createdAt;autoCreateTime:false;not null" json:"createdAt"`
	LastUpdatedAt DateTime `gorm:"column:lastUpdatedAt;not null" json:"lastUpdatedAt"`
}

func (Roles) TableName() string {
	return "roles"
}

func (m *Roles) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.LastUpdatedAt.IsZero() {
		m.LastUpdatedAt = DateTime{Time: now}
	}
	return nil
}

type SystemSettings struct {
	ID            int      `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	Label         string   `gorm:"column:label;uniqueIndex:system_settings_label_key;not null" json:"label"`
	Value         *string  `gorm:"column:value" json:"value"`
	CreatedAt     DateTime `gorm:"column:createdAt;autoCreateTime:false;not null" json:"createdAt"`
	LastUpdatedAt DateTime `gorm:"column:lastUpdatedAt;not null" json:"lastUpdatedAt"`
}

func (SystemSettings) TableName() string {
	return "system_settings"
}

func (m *SystemSettings) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.LastUpdatedAt.IsZero() {
		m.LastUpdatedAt = DateTime{Time: now}
	}
	return nil
}

type Users struct {
	ID                        int                         `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	Username                  *string                     `gorm:"column:username;uniqueIndex:users_username_key" json:"username"`
	Password                  string                      `gorm:"column:password;not null" json:"password"`
	PfpFilename               *string                     `gorm:"column:pfpFilename" json:"pfpFilename"`
	Role                      *string                     `gorm:"column:role;default:'default';not null" json:"role"`
	Suspended                 int                         `gorm:"column:suspended;size:32;default:0;not null" json:"suspended"`
	SeenRecoveryCodes         *bool                       `gorm:"column:seen_recovery_codes;default:false" json:"seen_recovery_codes"`
	CreatedAt                 DateTime                    `gorm:"column:createdAt;autoCreateTime:false;not null" json:"createdAt"`
	LastUpdatedAt             DateTime                    `gorm:"column:lastUpdatedAt;not null" json:"lastUpdatedAt"`
	DailyMessageLimit         *int                        `gorm:"column:dailyMessageLimit;size:32" json:"dailyMessageLimit"`
	Bio                       *string                     `gorm:"column:bio;default:''" json:"bio"`
	WebPushSubscriptionConfig *string                     `gorm:"column:web_push_subscription_config" json:"web_push_subscription_config"`
	WorkspaceChats            []WorkspaceChats            `gorm:"foreignKey:UserID;constraint:workspace_chats_user_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	WorkspaceUsers            []WorkspaceUsers            `gorm:"foreignKey:UserID;constraint:workspace_users_user_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	EmbedConfigs              []EmbedConfigs              `gorm:"foreignKey:UsersID;constraint:embed_configs_usersId_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	EmbedChats                []EmbedChats                `gorm:"foreignKey:UsersID;constraint:embed_chats_usersId_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	Threads                   []WorkspaceThreads          `gorm:"foreignKey:UserID;constraint:workspace_threads_user_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	RecoveryCodes             []RecoveryCodes             `gorm:"foreignKey:UserID;constraint:recovery_codes_user_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	PasswordResetTokens       []PasswordResetTokens       `gorm:"foreignKey:UserID;constraint:password_reset_tokens_user_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	WorkspaceAgentInvocations []WorkspaceAgentInvocations `gorm:"foreignKey:UserID;constraint:workspace_agent_invocations_user_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	SlashCommandPresets       []SlashCommandPresets       `gorm:"foreignKey:UserID;constraint:slash_command_presets_userId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	BrowserExtensionAPIKeys   []BrowserExtensionAPIKeys   `gorm:"foreignKey:UserID;constraint:browser_extension_api_keys_user_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	TemporaryAuthTokens       []TemporaryAuthTokens       `gorm:"foreignKey:UserID;constraint:temporary_auth_tokens_userId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	SystemPromptVariables     []SystemPromptVariables     `gorm:"foreignKey:UserID;constraint:system_prompt_variables_userId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	PromptHistory             []PromptHistory             `gorm:"foreignKey:ModifiedBy;constraint:prompt_history_modifiedBy_fkey,OnUpdate:CASCADE,OnDelete:SET NULL"`
	DesktopMobileDevices      []DesktopMobileDevices      `gorm:"foreignKey:UserID;constraint:desktop_mobile_devices_userId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	WorkspaceParsedFiles      []WorkspaceParsedFiles      `gorm:"foreignKey:UserID;constraint:workspace_parsed_files_userId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	Memories                  []Memories                  `gorm:"foreignKey:UserID;constraint:memories_user_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	WorkspaceChatSummaries    []WorkspaceChatSummaries    `gorm:"foreignKey:UserID;constraint:workspace_chat_summaries_user_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
}

func (Users) TableName() string {
	return "users"
}

func (m *Users) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.LastUpdatedAt.IsZero() {
		m.LastUpdatedAt = DateTime{Time: now}
	}
	return nil
}

type RecoveryCodes struct {
	ID        int      `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	UserID    int      `gorm:"column:user_id;index:recovery_codes_user_id_idx;size:32;not null" json:"user_id"`
	CodeHash  string   `gorm:"column:code_hash;not null" json:"code_hash"`
	CreatedAt DateTime `gorm:"column:createdAt;autoCreateTime:false;not null" json:"createdAt"`
	User      *Users   `gorm:"foreignKey:UserID;belongsTo"`
}

func (RecoveryCodes) TableName() string {
	return "recovery_codes"
}

func (m *RecoveryCodes) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

type PasswordResetTokens struct {
	ID        int      `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	UserID    int      `gorm:"column:user_id;index:password_reset_tokens_user_id_idx;size:32;not null" json:"user_id"`
	Token     string   `gorm:"column:token;uniqueIndex:password_reset_tokens_token_key;not null" json:"token"`
	ExpiresAt DateTime `gorm:"column:expiresAt;not null" json:"expiresAt"`
	CreatedAt DateTime `gorm:"column:createdAt;autoCreateTime:false;not null" json:"createdAt"`
	User      *Users   `gorm:"foreignKey:UserID;belongsTo"`
}

func (PasswordResetTokens) TableName() string {
	return "password_reset_tokens"
}

func (m *PasswordResetTokens) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

type DocumentVectors struct {
	ID            int      `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	DocID         string   `gorm:"column:docId;index:document_vectors_docId_idx;not null" json:"docId"`
	VectorID      string   `gorm:"column:vectorId;not null" json:"vectorId"`
	CreatedAt     DateTime `gorm:"column:createdAt;autoCreateTime:false;not null" json:"createdAt"`
	LastUpdatedAt DateTime `gorm:"column:lastUpdatedAt;not null" json:"lastUpdatedAt"`
}

func (DocumentVectors) TableName() string {
	return "document_vectors"
}

func (m *DocumentVectors) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.LastUpdatedAt.IsZero() {
		m.LastUpdatedAt = DateTime{Time: now}
	}
	return nil
}

type Workspaces struct {
	ID                         int                          `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	Name                       string                       `gorm:"column:name;not null" json:"name"`
	Slug                       string                       `gorm:"column:slug;uniqueIndex:workspaces_slug_key;not null" json:"slug"`
	VectorTag                  *string                      `gorm:"column:vectorTag" json:"vectorTag"`
	CreatedAt                  DateTime                     `gorm:"column:createdAt;autoCreateTime:false;not null" json:"createdAt"`
	OpenAiTemp                 *float64                     `gorm:"column:openAiTemp" json:"openAiTemp"`
	MessageHistoryOverflow     *string                      `gorm:"column:messageHistoryOverflow" json:"messageHistoryOverflow"`
	LastUpdatedAt              DateTime                     `gorm:"column:lastUpdatedAt;not null" json:"lastUpdatedAt"`
	OpenAiPrompt               *string                      `gorm:"column:openAiPrompt" json:"openAiPrompt"`
	SimilarityThreshold        *float64                     `gorm:"column:similarityThreshold;default:0.25" json:"similarityThreshold"`
	ChatProvider               *string                      `gorm:"column:chatProvider" json:"chatProvider"`
	ChatModel                  *string                      `gorm:"column:chatModel" json:"chatModel"`
	TopN                       *int                         `gorm:"column:topN;size:32;default:4" json:"topN"`
	ChatMode                   *string                      `gorm:"column:chatMode;default:'chat'" json:"chatMode"`
	PfpFilename                *string                      `gorm:"column:pfpFilename" json:"pfpFilename"`
	AgentProvider              *string                      `gorm:"column:agentProvider" json:"agentProvider"`
	AgentModel                 *string                      `gorm:"column:agentModel" json:"agentModel"`
	QueryRefusalResponse       *string                      `gorm:"column:queryRefusalResponse" json:"queryRefusalResponse"`
	VectorSearchMode           *string                      `gorm:"column:vectorSearchMode;default:'default'" json:"vectorSearchMode"`
	RouterID                   *int                         `gorm:"column:router_id;size:32" json:"router_id"`
	WorkspaceUsers             []WorkspaceUsers             `gorm:"foreignKey:WorkspaceID;constraint:workspace_users_workspace_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	Documents                  []WorkspaceDocuments         `gorm:"foreignKey:WorkspaceID;constraint:workspace_documents_workspaceId_fkey,OnUpdate:CASCADE,OnDelete:RESTRICT"`
	WorkspaceSuggestedMessages []WorkspaceSuggestedMessages `gorm:"foreignKey:WorkspaceID;constraint:workspace_suggested_messages_workspaceId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	EmbedConfigs               []EmbedConfigs               `gorm:"foreignKey:WorkspaceID;constraint:embed_configs_workspace_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	Threads                    []WorkspaceThreads           `gorm:"foreignKey:WorkspaceID;constraint:workspace_threads_workspace_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	WorkspaceAgentInvocations  []WorkspaceAgentInvocations  `gorm:"foreignKey:WorkspaceID;constraint:workspace_agent_invocations_workspace_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	PromptHistory              []PromptHistory              `gorm:"foreignKey:WorkspaceID;constraint:prompt_history_workspaceId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	WorkspaceParsedFiles       []WorkspaceParsedFiles       `gorm:"foreignKey:WorkspaceID;constraint:workspace_parsed_files_workspaceId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	Memories                   []Memories                   `gorm:"foreignKey:WorkspaceID;constraint:memories_workspace_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	WorkspaceChatSummaries     []WorkspaceChatSummaries     `gorm:"foreignKey:WorkspaceID;constraint:workspace_chat_summaries_workspace_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
}

func (Workspaces) TableName() string {
	return "workspaces"
}

func (m *Workspaces) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.LastUpdatedAt.IsZero() {
		m.LastUpdatedAt = DateTime{Time: now}
	}
	return nil
}

type WorkspaceThreads struct {
	ID                     int                      `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	Name                   string                   `gorm:"column:name;not null" json:"name"`
	Slug                   string                   `gorm:"column:slug;uniqueIndex:workspace_threads_slug_key;not null" json:"slug"`
	WorkspaceID            int                      `gorm:"column:workspace_id;index:workspace_threads_workspace_id_idx;size:32;not null" json:"workspace_id"`
	UserID                 *int                     `gorm:"column:user_id;index:workspace_threads_user_id_idx;size:32" json:"user_id"`
	CreatedAt              DateTime                 `gorm:"column:createdAt;autoCreateTime:false;not null" json:"createdAt"`
	LastUpdatedAt          DateTime                 `gorm:"column:lastUpdatedAt;not null" json:"lastUpdatedAt"`
	Workspace              *Workspaces              `gorm:"foreignKey:WorkspaceID;belongsTo"`
	User                   *Users                   `gorm:"foreignKey:UserID;belongsTo"`
	WorkspaceParsedFiles   []WorkspaceParsedFiles   `gorm:"foreignKey:ThreadID;constraint:workspace_parsed_files_threadId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
	WorkspaceChatSummaries []WorkspaceChatSummaries `gorm:"foreignKey:ThreadID;constraint:workspace_chat_summaries_thread_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
}

func (WorkspaceThreads) TableName() string {
	return "workspace_threads"
}

func (m *WorkspaceThreads) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.LastUpdatedAt.IsZero() {
		m.LastUpdatedAt = DateTime{Time: now}
	}
	return nil
}

type WorkspaceSuggestedMessages struct {
	ID            int         `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	WorkspaceID   int         `gorm:"column:workspaceId;index:workspace_suggested_messages_workspaceId_idx;size:32;not null" json:"workspaceId"`
	Heading       string      `gorm:"column:heading;not null" json:"heading"`
	Message       string      `gorm:"column:message;not null" json:"message"`
	CreatedAt     DateTime    `gorm:"column:createdAt;autoCreateTime:false;not null" json:"createdAt"`
	LastUpdatedAt DateTime    `gorm:"column:lastUpdatedAt;not null" json:"lastUpdatedAt"`
	Workspace     *Workspaces `gorm:"foreignKey:WorkspaceID;belongsTo"`
}

func (WorkspaceSuggestedMessages) TableName() string {
	return "workspace_suggested_messages"
}

func (m *WorkspaceSuggestedMessages) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.LastUpdatedAt.IsZero() {
		m.LastUpdatedAt = DateTime{Time: now}
	}
	return nil
}

type WorkspaceChats struct {
	ID              int      `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	WorkspaceID     int      `gorm:"column:workspaceId;index:workspace_chats_workspaceId_thread_id_api_session_id_idx,priority:1;size:32;not null" json:"workspaceId"`
	Prompt          string   `gorm:"column:prompt;not null" json:"prompt"`
	Response        string   `gorm:"column:response;not null" json:"response"`
	Include         *bool    `gorm:"column:include;default:true;not null" json:"include"`
	UserID          *int     `gorm:"column:user_id;index:workspace_chats_user_id_createdAt_idx,priority:1;size:32" json:"user_id"`
	ThreadID        *int     `gorm:"column:thread_id;index:workspace_chats_workspaceId_thread_id_api_session_id_idx,priority:2;index:workspace_chats_thread_id_idx;size:32" json:"thread_id"`
	APISessionID    *string  `gorm:"column:api_session_id;index:workspace_chats_workspaceId_thread_id_api_session_id_idx,priority:3" json:"api_session_id"`
	CreatedAt       DateTime `gorm:"column:createdAt;index:workspace_chats_user_id_createdAt_idx,priority:2;autoCreateTime:false;not null" json:"createdAt"`
	LastUpdatedAt   DateTime `gorm:"column:lastUpdatedAt;not null" json:"lastUpdatedAt"`
	FeedbackScore   *bool    `gorm:"column:feedbackScore" json:"feedbackScore"`
	MemoryProcessed *bool    `gorm:"column:memory_processed" json:"memory_processed"`
	Users           *Users   `gorm:"foreignKey:UserID;belongsTo"`
}

func (WorkspaceChats) TableName() string {
	return "workspace_chats"
}

func (m *WorkspaceChats) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.LastUpdatedAt.IsZero() {
		m.LastUpdatedAt = DateTime{Time: now}
	}
	return nil
}

type WorkspaceChatSummaries struct {
	ID             int               `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	WorkspaceID    int               `gorm:"column:workspace_id;index:workspace_chat_summaries_workspace_id_thread_id_user_id_idx,priority:1;size:32;not null" json:"workspace_id"`
	ThreadID       *int              `gorm:"column:thread_id;index:workspace_chat_summaries_workspace_id_thread_id_user_id_idx,priority:2;size:32" json:"thread_id"`
	UserID         *int              `gorm:"column:user_id;index:workspace_chat_summaries_workspace_id_thread_id_user_id_idx,priority:3;size:32" json:"user_id"`
	Summary        string            `gorm:"column:summary;not null" json:"summary"`
	LastChatID     int               `gorm:"column:last_chat_id;size:32;not null" json:"last_chat_id"`
	MarkerChatID   *int              `gorm:"column:marker_chat_id;size:32" json:"marker_chat_id"`
	ChatCount      int               `gorm:"column:chat_count;size:32;default:0;not null" json:"chat_count"`
	OriginalTokens int               `gorm:"column:original_tokens;size:32;default:0;not null" json:"original_tokens"`
	SummaryTokens  int               `gorm:"column:summary_tokens;size:32;default:0;not null" json:"summary_tokens"`
	CreatedAt      DateTime          `gorm:"column:created_at;autoCreateTime:false;not null" json:"created_at"`
	Workspace      *Workspaces       `gorm:"foreignKey:WorkspaceID;belongsTo"`
	Thread         *WorkspaceThreads `gorm:"foreignKey:ThreadID;belongsTo"`
	User           *Users            `gorm:"foreignKey:UserID;belongsTo"`
}

func (WorkspaceChatSummaries) TableName() string {
	return "workspace_chat_summaries"
}

func (m *WorkspaceChatSummaries) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

type WorkspaceAgentInvocations struct {
	ID            int         `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	UUID          string      `gorm:"column:uuid;uniqueIndex:workspace_agent_invocations_uuid_key;index:workspace_agent_invocations_uuid_idx;not null" json:"uuid"`
	Prompt        string      `gorm:"column:prompt;not null" json:"prompt"`
	Closed        bool        `gorm:"column:closed;default:false;not null" json:"closed"`
	UserID        *int        `gorm:"column:user_id;size:32" json:"user_id"`
	ThreadID      *int        `gorm:"column:thread_id;size:32" json:"thread_id"`
	WorkspaceID   int         `gorm:"column:workspace_id;size:32;not null" json:"workspace_id"`
	CreatedAt     DateTime    `gorm:"column:createdAt;autoCreateTime:false;not null" json:"createdAt"`
	LastUpdatedAt DateTime    `gorm:"column:lastUpdatedAt;not null" json:"lastUpdatedAt"`
	User          *Users      `gorm:"foreignKey:UserID;belongsTo"`
	Workspace     *Workspaces `gorm:"foreignKey:WorkspaceID;belongsTo"`
}

func (WorkspaceAgentInvocations) TableName() string {
	return "workspace_agent_invocations"
}

func (m *WorkspaceAgentInvocations) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.LastUpdatedAt.IsZero() {
		m.LastUpdatedAt = DateTime{Time: now}
	}
	return nil
}

type WorkspaceUsers struct {
	ID            int         `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	UserID        int         `gorm:"column:user_id;index:workspace_users_user_id_idx;size:32;not null" json:"user_id"`
	WorkspaceID   int         `gorm:"column:workspace_id;index:workspace_users_workspace_id_idx;size:32;not null" json:"workspace_id"`
	CreatedAt     DateTime    `gorm:"column:createdAt;autoCreateTime:false;not null" json:"createdAt"`
	LastUpdatedAt DateTime    `gorm:"column:lastUpdatedAt;not null" json:"lastUpdatedAt"`
	Workspaces    *Workspaces `gorm:"foreignKey:WorkspaceID;belongsTo"`
	Users         *Users      `gorm:"foreignKey:UserID;belongsTo"`
}

func (WorkspaceUsers) TableName() string {
	return "workspace_users"
}

func (m *WorkspaceUsers) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.LastUpdatedAt.IsZero() {
		m.LastUpdatedAt = DateTime{Time: now}
	}
	return nil
}

type CacheData struct {
	ID            int       `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	Name          string    `gorm:"column:name;not null" json:"name"`
	Data          string    `gorm:"column:data;not null" json:"data"`
	BelongsTo     *string   `gorm:"column:belongsTo" json:"belongsTo"`
	ByID          *int      `gorm:"column:byId;size:32" json:"byId"`
	ExpiresAt     *DateTime `gorm:"column:expiresAt" json:"expiresAt"`
	CreatedAt     DateTime  `gorm:"column:createdAt;autoCreateTime:false;not null" json:"createdAt"`
	LastUpdatedAt DateTime  `gorm:"column:lastUpdatedAt;not null" json:"lastUpdatedAt"`
}

func (CacheData) TableName() string {
	return "cache_data"
}

func (m *CacheData) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.LastUpdatedAt.IsZero() {
		m.LastUpdatedAt = DateTime{Time: now}
	}
	return nil
}

type EmbedConfigs struct {
	ID                       int          `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	UUID                     string       `gorm:"column:uuid;uniqueIndex:embed_configs_uuid_key;not null" json:"uuid"`
	Enabled                  bool         `gorm:"column:enabled;default:false;not null" json:"enabled"`
	ChatMode                 *string      `gorm:"column:chat_mode;default:'query';not null" json:"chat_mode"`
	AllowlistDomains         *string      `gorm:"column:allowlist_domains" json:"allowlist_domains"`
	AllowModelOverride       bool         `gorm:"column:allow_model_override;default:false;not null" json:"allow_model_override"`
	AllowTemperatureOverride bool         `gorm:"column:allow_temperature_override;default:false;not null" json:"allow_temperature_override"`
	AllowPromptOverride      bool         `gorm:"column:allow_prompt_override;default:false;not null" json:"allow_prompt_override"`
	MaxChatsPerDay           *int         `gorm:"column:max_chats_per_day;size:32" json:"max_chats_per_day"`
	MaxChatsPerSession       *int         `gorm:"column:max_chats_per_session;size:32" json:"max_chats_per_session"`
	MessageLimit             *int         `gorm:"column:message_limit;size:32;default:20" json:"message_limit"`
	WorkspaceID              int          `gorm:"column:workspace_id;size:32;not null" json:"workspace_id"`
	CreatedBy                *int         `gorm:"column:createdBy;size:32" json:"createdBy"`
	UsersID                  *int         `gorm:"column:usersId;size:32" json:"usersId"`
	CreatedAt                DateTime     `gorm:"column:createdAt;autoCreateTime:false;not null" json:"createdAt"`
	Workspace                *Workspaces  `gorm:"foreignKey:WorkspaceID;belongsTo"`
	Users                    *Users       `gorm:"belongsTo"`
	EmbedChats               []EmbedChats `gorm:"foreignKey:EmbedID;constraint:embed_chats_embed_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
}

func (EmbedConfigs) TableName() string {
	return "embed_configs"
}

func (m *EmbedConfigs) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

type EmbedChats struct {
	ID                    int           `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	Prompt                string        `gorm:"column:prompt;not null" json:"prompt"`
	Response              string        `gorm:"column:response;not null" json:"response"`
	SessionID             string        `gorm:"column:session_id;index:embed_chats_embed_id_session_id_createdAt_idx,priority:2;not null" json:"session_id"`
	Include               *bool         `gorm:"column:include;default:true;not null" json:"include"`
	ConnectionInformation *string       `gorm:"column:connection_information" json:"connection_information"`
	EmbedID               int           `gorm:"column:embed_id;index:embed_chats_embed_id_session_id_createdAt_idx,priority:1;index:embed_chats_embed_id_createdAt_idx,priority:1;size:32;not null" json:"embed_id"`
	UsersID               *int          `gorm:"column:usersId;size:32" json:"usersId"`
	FeedbackScore         *bool         `gorm:"column:feedbackScore" json:"feedbackScore"`
	CreatedAt             DateTime      `gorm:"column:createdAt;index:embed_chats_embed_id_session_id_createdAt_idx,priority:3;index:embed_chats_embed_id_createdAt_idx,priority:2;autoCreateTime:false;not null" json:"createdAt"`
	EmbedConfig           *EmbedConfigs `gorm:"foreignKey:EmbedID;belongsTo"`
	Users                 *Users        `gorm:"belongsTo"`
}

func (EmbedChats) TableName() string {
	return "embed_chats"
}

func (m *EmbedChats) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

type EventLogs struct {
	ID         int      `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	Event      string   `gorm:"column:event;index:event_logs_event_idx;not null" json:"event"`
	Metadata   *string  `gorm:"column:metadata" json:"metadata"`
	UserID     *int     `gorm:"column:userId;size:32" json:"userId"`
	OccurredAt DateTime `gorm:"column:occurredAt;not null" json:"occurredAt"`
}

func (EventLogs) TableName() string {
	return "event_logs"
}

func (m *EventLogs) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.OccurredAt.IsZero() {
		m.OccurredAt = DateTime{Time: now}
	}
	return nil
}

type SlashCommandPresets struct {
	ID            int      `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	Command       string   `gorm:"column:command;uniqueIndex:slash_command_presets_uid_command_key,priority:2;not null" json:"command"`
	Prompt        string   `gorm:"column:prompt;not null" json:"prompt"`
	Description   string   `gorm:"column:description;not null" json:"description"`
	UID           int      `gorm:"column:uid;uniqueIndex:slash_command_presets_uid_command_key,priority:1;size:32;default:0;not null" json:"uid"`
	UserID        *int     `gorm:"column:userId;size:32" json:"userId"`
	CreatedAt     DateTime `gorm:"column:createdAt;autoCreateTime:false;not null" json:"createdAt"`
	LastUpdatedAt DateTime `gorm:"column:lastUpdatedAt;not null" json:"lastUpdatedAt"`
	User          *Users   `gorm:"foreignKey:UserID;belongsTo"`
}

func (SlashCommandPresets) TableName() string {
	return "slash_command_presets"
}

func (m *SlashCommandPresets) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.LastUpdatedAt.IsZero() {
		m.LastUpdatedAt = DateTime{Time: now}
	}
	return nil
}

type DocumentSyncQueues struct {
	ID             int                      `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	StaleAfterMs   *int                     `gorm:"column:staleAfterMs;size:32;default:604800000;not null" json:"staleAfterMs"`
	NextSyncAt     DateTime                 `gorm:"column:nextSyncAt;not null" json:"nextSyncAt"`
	CreatedAt      DateTime                 `gorm:"column:createdAt;autoCreateTime:false;not null" json:"createdAt"`
	LastSyncedAt   DateTime                 `gorm:"column:lastSyncedAt;not null" json:"lastSyncedAt"`
	WorkspaceDocID int                      `gorm:"column:workspaceDocId;uniqueIndex:document_sync_queues_workspaceDocId_key;size:32;not null" json:"workspaceDocId"`
	WorkspaceDoc   *WorkspaceDocuments      `gorm:"foreignKey:WorkspaceDocID;belongsTo"`
	Runs           []DocumentSyncExecutions `gorm:"foreignKey:QueueID;constraint:document_sync_executions_queueId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
}

func (DocumentSyncQueues) TableName() string {
	return "document_sync_queues"
}

func (m *DocumentSyncQueues) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.LastSyncedAt.IsZero() {
		m.LastSyncedAt = DateTime{Time: now}
	}
	return nil
}

type DocumentSyncExecutions struct {
	ID        int                 `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	QueueID   int                 `gorm:"column:queueId;size:32;not null" json:"queueId"`
	Status    *string             `gorm:"column:status;default:'unknown';not null" json:"status"`
	Result    *string             `gorm:"column:result" json:"result"`
	CreatedAt DateTime            `gorm:"column:createdAt;autoCreateTime:false;not null" json:"createdAt"`
	Queue     *DocumentSyncQueues `gorm:"foreignKey:QueueID;belongsTo"`
}

func (DocumentSyncExecutions) TableName() string {
	return "document_sync_executions"
}

func (m *DocumentSyncExecutions) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

type BrowserExtensionAPIKeys struct {
	ID            int      `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	Key           string   `gorm:"column:key;uniqueIndex:browser_extension_api_keys_key_key;not null" json:"key"`
	UserID        *int     `gorm:"column:user_id;index:browser_extension_api_keys_user_id_idx;size:32" json:"user_id"`
	CreatedAt     DateTime `gorm:"column:createdAt;autoCreateTime:false;not null" json:"createdAt"`
	LastUpdatedAt DateTime `gorm:"column:lastUpdatedAt;not null" json:"lastUpdatedAt"`
	User          *Users   `gorm:"foreignKey:UserID;belongsTo"`
}

func (BrowserExtensionAPIKeys) TableName() string {
	return "browser_extension_api_keys"
}

func (m *BrowserExtensionAPIKeys) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.LastUpdatedAt.IsZero() {
		m.LastUpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*BrowserExtensionAPIKeys) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("LastUpdatedAt") {
		tx.Statement.SetColumn("LastUpdatedAt", DateTime{Time: now})
	}
	return nil
}

type TemporaryAuthTokens struct {
	ID        int      `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	Token     string   `gorm:"column:token;uniqueIndex:temporary_auth_tokens_token_key;index:temporary_auth_tokens_token_idx;not null" json:"token"`
	UserID    int      `gorm:"column:userId;index:temporary_auth_tokens_userId_idx;size:32;not null" json:"userId"`
	ExpiresAt DateTime `gorm:"column:expiresAt;not null" json:"expiresAt"`
	CreatedAt DateTime `gorm:"column:createdAt;autoCreateTime:false;not null" json:"createdAt"`
	User      *Users   `gorm:"foreignKey:UserID;belongsTo"`
}

func (TemporaryAuthTokens) TableName() string {
	return "temporary_auth_tokens"
}

func (m *TemporaryAuthTokens) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

type SystemPromptVariables struct {
	ID          int      `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	Key         string   `gorm:"column:key;uniqueIndex:system_prompt_variables_key_key;not null" json:"key"`
	Value       *string  `gorm:"column:value" json:"value"`
	Description *string  `gorm:"column:description" json:"description"`
	Type        *string  `gorm:"column:type;default:'system';not null" json:"type"`
	UserID      *int     `gorm:"column:userId;index:system_prompt_variables_userId_idx;size:32" json:"userId"`
	CreatedAt   DateTime `gorm:"column:createdAt;autoCreateTime:false;not null" json:"createdAt"`
	UpdatedAt   DateTime `gorm:"column:updatedAt;autoUpdateTime:false;not null" json:"updatedAt"`
	User        *Users   `gorm:"foreignKey:UserID;belongsTo"`
}

func (SystemPromptVariables) TableName() string {
	return "system_prompt_variables"
}

func (m *SystemPromptVariables) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

func (*SystemPromptVariables) BeforeUpdate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if !tx.Statement.Changed("UpdatedAt") {
		tx.Statement.SetColumn("UpdatedAt", DateTime{Time: now})
	}
	return nil
}

type PromptHistory struct {
	ID          int         `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	WorkspaceID int         `gorm:"column:workspaceId;index:prompt_history_workspaceId_idx;size:32;not null" json:"workspaceId"`
	Prompt      string      `gorm:"column:prompt;not null" json:"prompt"`
	ModifiedBy  *int        `gorm:"column:modifiedBy;size:32" json:"modifiedBy"`
	ModifiedAt  DateTime    `gorm:"column:modifiedAt;not null" json:"modifiedAt"`
	Workspace   *Workspaces `gorm:"foreignKey:WorkspaceID;belongsTo"`
	User        *Users      `gorm:"foreignKey:ModifiedBy;belongsTo"`
}

func (PromptHistory) TableName() string {
	return "prompt_history"
}

func (m *PromptHistory) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.ModifiedAt.IsZero() {
		m.ModifiedAt = DateTime{Time: now}
	}
	return nil
}

type DesktopMobileDevices struct {
	ID         int      `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	DeviceOs   string   `gorm:"column:deviceOs;not null" json:"deviceOs"`
	DeviceName string   `gorm:"column:deviceName;not null" json:"deviceName"`
	Token      string   `gorm:"column:token;uniqueIndex:desktop_mobile_devices_token_key;not null" json:"token"`
	Approved   bool     `gorm:"column:approved;default:false;not null" json:"approved"`
	UserID     *int     `gorm:"column:userId;index:desktop_mobile_devices_userId_idx;size:32" json:"userId"`
	CreatedAt  DateTime `gorm:"column:createdAt;autoCreateTime:false;not null" json:"createdAt"`
	User       *Users   `gorm:"foreignKey:UserID;belongsTo"`
}

func (DesktopMobileDevices) TableName() string {
	return "desktop_mobile_devices"
}

func (m *DesktopMobileDevices) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

type WorkspaceParsedFiles struct {
	ID                 int               `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	Filename           string            `gorm:"column:filename;uniqueIndex:workspace_parsed_files_filename_key;not null" json:"filename"`
	WorkspaceID        int               `gorm:"column:workspaceId;index:workspace_parsed_files_workspaceId_idx;size:32;not null" json:"workspaceId"`
	UserID             *int              `gorm:"column:userId;index:workspace_parsed_files_userId_idx;size:32" json:"userId"`
	ThreadID           *int              `gorm:"column:threadId;size:32" json:"threadId"`
	Metadata           *string           `gorm:"column:metadata" json:"metadata"`
	TokenCountEstimate *int              `gorm:"column:tokenCountEstimate;size:32;default:0" json:"tokenCountEstimate"`
	CreatedAt          DateTime          `gorm:"column:createdAt;autoCreateTime:false;not null" json:"createdAt"`
	Workspace          *Workspaces       `gorm:"foreignKey:WorkspaceID;belongsTo"`
	User               *Users            `gorm:"foreignKey:UserID;belongsTo"`
	Thread             *WorkspaceThreads `gorm:"foreignKey:ThreadID;belongsTo"`
}

func (WorkspaceParsedFiles) TableName() string {
	return "workspace_parsed_files"
}

func (m *WorkspaceParsedFiles) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	return nil
}

type ExternalCommunicationConnectors struct {
	ID            int      `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	Type          string   `gorm:"column:type;uniqueIndex:external_communication_connectors_type_key;not null" json:"type"`
	Config        *string  `gorm:"column:config;default:'{}';not null" json:"config"`
	Active        bool     `gorm:"column:active;default:false;not null" json:"active"`
	CreatedAt     DateTime `gorm:"column:createdAt;autoCreateTime:false;not null" json:"createdAt"`
	LastUpdatedAt DateTime `gorm:"column:lastUpdatedAt;not null" json:"lastUpdatedAt"`
}

func (ExternalCommunicationConnectors) TableName() string {
	return "external_communication_connectors"
}

func (m *ExternalCommunicationConnectors) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.LastUpdatedAt.IsZero() {
		m.LastUpdatedAt = DateTime{Time: now}
	}
	return nil
}

type ScheduledJobs struct {
	ID        int                `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	Name      string             `gorm:"column:name;not null" json:"name"`
	Prompt    string             `gorm:"column:prompt;not null" json:"prompt"`
	Tools     *string            `gorm:"column:tools" json:"tools"`
	Schedule  string             `gorm:"column:schedule;not null" json:"schedule"`
	Enabled   *bool              `gorm:"column:enabled;default:true;not null" json:"enabled"`
	LastRunAt *DateTime          `gorm:"column:lastRunAt" json:"lastRunAt"`
	NextRunAt *DateTime          `gorm:"column:nextRunAt" json:"nextRunAt"`
	CreatedAt DateTime           `gorm:"column:createdAt;autoCreateTime:false;not null" json:"createdAt"`
	UpdatedAt DateTime           `gorm:"column:updatedAt;autoUpdateTime:false;not null" json:"updatedAt"`
	Runs      []ScheduledJobRuns `gorm:"foreignKey:JobID;constraint:scheduled_job_runs_jobId_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
}

func (ScheduledJobs) TableName() string {
	return "scheduled_jobs"
}

func (m *ScheduledJobs) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

type ScheduledJobRuns struct {
	ID          int            `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	JobID       int            `gorm:"column:jobId;index:scheduled_job_runs_jobId_idx;size:32;not null" json:"jobId"`
	Status      *string        `gorm:"column:status;default:'queued';not null" json:"status"`
	Result      *string        `gorm:"column:result" json:"result"`
	Error       *string        `gorm:"column:error" json:"error"`
	StartedAt   DateTime       `gorm:"column:startedAt;not null" json:"startedAt"`
	CompletedAt *DateTime      `gorm:"column:completedAt" json:"completedAt"`
	ReadAt      *DateTime      `gorm:"column:readAt" json:"readAt"`
	Job         *ScheduledJobs `gorm:"foreignKey:JobID;belongsTo"`
}

func (ScheduledJobRuns) TableName() string {
	return "scheduled_job_runs"
}

func (m *ScheduledJobRuns) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.StartedAt.IsZero() {
		m.StartedAt = DateTime{Time: now}
	}
	return nil
}

type Memories struct {
	ID          int         `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	UserID      *int        `gorm:"column:user_id;index:memories_user_id_workspace_id_idx,priority:1;index:memories_user_id_scope_idx,priority:1;size:32" json:"user_id"`
	WorkspaceID *int        `gorm:"column:workspace_id;index:memories_user_id_workspace_id_idx,priority:2;size:32" json:"workspace_id"`
	Scope       *string     `gorm:"column:scope;index:memories_user_id_scope_idx,priority:2;default:'workspace';not null" json:"scope"`
	Content     string      `gorm:"column:content;not null" json:"content"`
	LastUsedAt  *DateTime   `gorm:"column:last_used_at" json:"last_used_at"`
	CreatedAt   DateTime    `gorm:"column:created_at;autoCreateTime:false;not null" json:"created_at"`
	UpdatedAt   DateTime    `gorm:"column:updated_at;autoUpdateTime:false;not null" json:"updated_at"`
	User        *Users      `gorm:"foreignKey:UserID;belongsTo"`
	Workspace   *Workspaces `gorm:"foreignKey:WorkspaceID;belongsTo"`
}

func (Memories) TableName() string {
	return "memories"
}

func (m *Memories) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.UpdatedAt.IsZero() {
		m.UpdatedAt = DateTime{Time: now}
	}
	return nil
}

type ModelRouters struct {
	ID               int                `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	Name             string             `gorm:"column:name;uniqueIndex:model_routers_name_key;not null" json:"name"`
	Description      *string            `gorm:"column:description" json:"description"`
	FallbackProvider string             `gorm:"column:fallback_provider;not null" json:"fallback_provider"`
	FallbackModel    string             `gorm:"column:fallback_model;not null" json:"fallback_model"`
	CooldownSeconds  *int               `gorm:"column:cooldown_seconds;size:32;default:30;not null" json:"cooldown_seconds"`
	CreatedBy        *int               `gorm:"column:created_by;size:32" json:"created_by"`
	CreatedAt        DateTime           `gorm:"column:createdAt;autoCreateTime:false;not null" json:"createdAt"`
	LastUpdatedAt    DateTime           `gorm:"column:lastUpdatedAt;not null" json:"lastUpdatedAt"`
	Rules            []ModelRouterRules `gorm:"foreignKey:RouterID;constraint:model_router_rules_router_id_fkey,OnUpdate:CASCADE,OnDelete:CASCADE"`
}

func (ModelRouters) TableName() string {
	return "model_routers"
}

func (m *ModelRouters) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.LastUpdatedAt.IsZero() {
		m.LastUpdatedAt = DateTime{Time: now}
	}
	return nil
}

type ModelRouterRules struct {
	ID             int           `gorm:"column:id;primaryKey;autoIncrement;size:32" json:"id"`
	RouterID       int           `gorm:"column:router_id;uniqueIndex:model_router_rules_router_id_title_key,priority:1;index:model_router_rules_router_id_idx;index:model_router_rules_router_id_enabled_priority_idx,priority:1;size:32;not null" json:"router_id"`
	Enabled        *bool         `gorm:"column:enabled;index:model_router_rules_router_id_enabled_priority_idx,priority:2;default:true;not null" json:"enabled"`
	Priority       int           `gorm:"column:priority;index:model_router_rules_router_id_enabled_priority_idx,priority:3;size:32;not null" json:"priority"`
	Type           *string       `gorm:"column:type;default:'calculated';not null" json:"type"`
	Title          string        `gorm:"column:title;uniqueIndex:model_router_rules_router_id_title_key,priority:2;not null" json:"title"`
	Description    *string       `gorm:"column:description" json:"description"`
	ConditionLogic *string       `gorm:"column:condition_logic" json:"condition_logic"`
	Conditions     *string       `gorm:"column:conditions" json:"conditions"`
	RouteProvider  string        `gorm:"column:route_provider;not null" json:"route_provider"`
	RouteModel     string        `gorm:"column:route_model;not null" json:"route_model"`
	CreatedBy      *int          `gorm:"column:created_by;size:32" json:"created_by"`
	CreatedAt      DateTime      `gorm:"column:createdAt;autoCreateTime:false;not null" json:"createdAt"`
	LastUpdatedAt  DateTime      `gorm:"column:lastUpdatedAt;not null" json:"lastUpdatedAt"`
	Router         *ModelRouters `gorm:"foreignKey:RouterID;belongsTo"`
}

func (ModelRouterRules) TableName() string {
	return "model_router_rules"
}

func (m *ModelRouterRules) BeforeCreate(tx *gorm.DB) error {
	now := tx.NowFunc().UTC().Truncate(time.Millisecond)
	if m.CreatedAt.IsZero() {
		m.CreatedAt = DateTime{Time: now}
	}
	if m.LastUpdatedAt.IsZero() {
		m.LastUpdatedAt = DateTime{Time: now}
	}
	return nil
}

type DateTime struct{ time.Time }

func (DateTime) GormDataType() string {
	return "time"
}

func (dateTime DateTime) Value() (driver.Value, error) {
	return dateTime.UTC().Truncate(time.Millisecond).Format("2006-01-02T15:04:05.000-07:00"), nil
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
