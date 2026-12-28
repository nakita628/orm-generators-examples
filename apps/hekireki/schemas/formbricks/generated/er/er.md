```mermaid
erDiagram
    User |o--o{ ApiKey : "(id) - (createdBy)"
    Organization ||--o{ ApiKey : "(id) - (organizationId)"
    ApiKey ||--o{ ApiKeyWorkspace : "(id) - (apiKeyId)"
    Workspace ||--o{ ApiKeyWorkspace : "(id) - (workspaceId)"
    User |o--o{ Account : "(id) - (userId)"
    User ||--o{ Session : "(id) - (userId)"
    User ||--o| TwoFactor : "(id) - (userId)"
    User ||--o| PasswordResetToken : "(id) - (userId)"
    Organization ||--o{ BrandKit : "(id) - (organizationId)"
    BrandKit ||--o{ BrandKitWorkspace : "(id) - (brandKitId)"
    Workspace ||--o{ BrandKitWorkspace : "(id) - (workspaceId)"
    BrandKit ||--o{ BrandKitRetainedFile : "(id) - (brandKitId)"
    Workspace ||--o{ Chart : "(id) - (workspaceId)"
    User |o--o{ Chart : "(id) - (createdBy)"
    FeedbackDirectory ||--o{ Chart : "(id) - (feedbackDirectoryId)"
    ContactAttributeKey ||--o{ ContactAttribute : "(id) - (attributeKeyId)"
    Contact ||--o{ ContactAttribute : "(id) - (contactId)"
    Workspace |o--o{ ContactAttributeKey : "(id) - (workspaceId)"
    ContactDirectory |o--o{ ContactAttributeKey : "(id) - (directoryId)"
    Workspace |o--o{ Contact : "(id) - (workspaceId)"
    ContactDirectory |o--o{ Contact : "(id) - (directoryId)"
    Workspace |o--o{ Segment : "(id) - (workspaceId)"
    ContactDirectory |o--o{ Segment : "(id) - (directoryId)"
    Organization ||--o{ ContactDirectory : "(id) - (organizationId)"
    Workspace ||--o{ Creative : "(id) - (workspaceId)"
    User |o--o{ Creative : "(id) - (createdBy)"
    Survey |o--o{ Creative : "(id) - (surveyId)"
    BrandKit |o--o{ Creative : "(id) - (brandKitId)"
    Creative |o--o{ Creative : "(id) - (popupId)"
    Creative ||--o{ CreativeDailyStat : "(id) - (creativeId)"
    Creative ||--o{ CreativeDailyPageStat : "(id) - (creativeId)"
    Creative ||--o{ CreativeTrigger : "(id) - (creativeId)"
    ActionClass ||--o{ CreativeTrigger : "(id) - (actionClassId)"
    Language ||--o{ CreativeLanguage : "(id) - (languageId)"
    Creative ||--o{ CreativeLanguage : "(id) - (creativeId)"
    Workspace ||--o{ EmbeddedFieldLabel : "(id) - (workspaceId)"
    Workspace ||--o{ Dashboard : "(id) - (workspaceId)"
    User |o--o{ Dashboard : "(id) - (createdBy)"
    Dashboard ||--o{ DashboardPage : "(id) - (dashboardId)"
    DashboardPage ||--o{ DashboardPageTeam : "(id) - (pageId)"
    Team ||--o{ DashboardPageTeam : "(id) - (teamId)"
    Dashboard ||--o{ DashboardWidget : "(id) - (dashboardId)"
    DashboardPage ||--o{ DashboardWidget : "(id) - (pageId)"
    Chart |o--o{ DashboardWidget : "(id) - (chartId)"
    Survey ||--o{ Distribution : "(id) - (surveyId)"
    Workspace ||--o{ Distribution : "(id) - (workspaceId)"
    Survey |o--o{ EmbeddedData : "(id) - (surveyId)"
    Workspace ||--o{ EmbeddedData : "(id) - (workspaceId)"
    Survey ||--o{ SurveyEmbeddedData : "(id) - (surveyId)"
    EmbeddedData ||--o{ SurveyEmbeddedData : "(id) - (embeddedDataId)"
    KnowledgeGraph ||--o{ FeedbackDirectory : "(id) - (knowledgeGraphId)"
    Organization ||--o{ FeedbackDirectory : "(id) - (organizationId)"
    FeedbackDirectory ||--o{ FeedbackDirectoryViewerCondition : "(id) - (feedbackDirectoryId)"
    MemberAttributeKey |o--o{ FeedbackDirectoryViewerCondition : "(id) - (attributeKeyId)"
    FeedbackDirectory ||--o{ FeedbackDirectoryWorkspace : "(id) - (feedbackDirectoryId)"
    Workspace ||--o{ FeedbackDirectoryWorkspace : "(id) - (workspaceId)"
    Workspace ||--o{ FeedbackSource : "(id) - (workspaceId)"
    FeedbackDirectory ||--o{ FeedbackSource : "(id) - (feedbackDirectoryId)"
    User |o--o{ FeedbackSource : "(id) - (createdBy)"
    FeedbackDirectoryWorkspace ||--o{ FeedbackSource : "(feedbackDirectoryId) - (feedbackDirectoryId)"
    FeedbackSource ||--o{ FeedbackSourceSurveyScope : "(id) - (feedbackSourceId)"
    Survey ||--o{ FeedbackSourceSurveyScope : "(id) - (surveyId)"
    FeedbackSource ||--o{ FeedbackSourceFormbricksMapping : "(id) - (feedbackSourceId)"
    Survey ||--o{ FeedbackSourceFormbricksMapping : "(id) - (surveyId)"
    FeedbackSource ||--o{ FeedbackSourceFieldMapping : "(id) - (feedbackSourceId)"
    Workspace ||--o{ Integration : "(id) - (workspaceId)"
    Organization ||--o{ KnowledgeGraph : "(id) - (organizationId)"
    KnowledgeGraph ||--o{ KnowledgeGraphRevision : "(id) - (graphId)"
    User ||--o{ McpGrant : "(id) - (userId)"
    oauthClient ||--o{ McpGrant : "(clientId) - (clientId)"
    McpGrant ||--o{ McpGrantOrganization : "(id) - (grantId)"
    Organization ||--o{ McpGrantOrganization : "(id) - (organizationId)"
    McpGrant ||--o{ McpGrantWorkspace : "(id) - (grantId)"
    Workspace ||--o{ McpGrantWorkspace : "(id) - (workspaceId)"
    User |o--o{ oauthClient : "(id) - (userId)"
    oauthClient ||--o{ oauthAccessToken : "(clientId) - (clientId)"
    Session |o--o{ oauthAccessToken : "(id) - (sessionId)"
    User |o--o{ oauthAccessToken : "(id) - (userId)"
    oauthRefreshToken |o--o{ oauthAccessToken : "(id) - (refreshId)"
    oauthClient ||--o{ oauthRefreshToken : "(clientId) - (clientId)"
    Session |o--o{ oauthRefreshToken : "(id) - (sessionId)"
    User ||--o{ oauthRefreshToken : "(id) - (userId)"
    oauthClient ||--o{ oauthConsent : "(clientId) - (clientId)"
    User |o--o{ oauthConsent : "(id) - (userId)"
    oauthClient ||--o{ oauthClientResource : "(clientId) - (clientId)"
    oauthResource ||--o{ oauthClientResource : "(identifier) - (resourceId)"
    BrandKit |o--o| Organization : "(id) - (defaultBrandKitId)"
    Organization ||--o| OrganizationBilling : "(id) - (organizationId)"
    Organization ||--o{ OrganizationSetupCheckout : "(id) - (organizationId)"
    Organization ||--o{ Membership : "(id) - (organizationId)"
    User ||--o{ Membership : "(id) - (userId)"
    Organization ||--o{ MemberAttributeKey : "(id) - (organizationId)"
    MemberAttributeKey ||--o{ MemberAttributeValue : "(id) - (attributeKeyId)"
    Membership ||--o{ MemberAttributeValue : "(userId) - (userId)"
    Invite ||--o{ InviteAttributeValue : "(id) - (inviteId)"
    MemberAttributeKey ||--o{ InviteAttributeValue : "(id) - (attributeKeyId)"
    Organization ||--o{ Invite : "(id) - (organizationId)"
    User ||--o{ Invite : "(id) - (creatorId)"
    User |o--o{ Invite : "(id) - (acceptorId)"
    Survey ||--o{ Response : "(id) - (surveyId)"
    Contact |o--o{ Response : "(id) - (contactId)"
    Display |o--o| Response : "(id) - (displayId)"
    SurveyInvite |o--o| Response : "(id) - (inviteId)"
    Distribution |o--o{ Response : "(id) - (distributionId)"
    Workspace ||--o{ Tag : "(id) - (workspaceId)"
    Response ||--o{ TagsOnResponses : "(id) - (responseId)"
    Tag ||--o{ TagsOnResponses : "(id) - (tagId)"
    Survey ||--o{ AttachmentExport : "(id) - (surveyId)"
    Workspace ||--o{ AttachmentExport : "(id) - (workspaceId)"
    User |o--o{ AttachmentExport : "(id) - (requestedById)"
    Organization ||--o{ RetentionPolicy : "(id) - (organizationId)"
    User |o--o{ RetentionPolicy : "(id) - (updatedById)"
    Organization ||--o{ RetentionExemption : "(id) - (organizationId)"
    Survey |o--o{ RetentionExemption : "(id) - (surveyId)"
    User |o--o{ RetentionExemption : "(id) - (createdById)"
    User |o--o{ RetentionExemption : "(id) - (revokedById)"
    Organization ||--o{ RetentionRun : "(id) - (organizationId)"
    RetentionRun ||--o{ RetentionRunItem : "(id) - (runId)"
    Organization ||--o{ RetentionNotice : "(id) - (organizationId)"
    Survey |o--o{ RetentionNotice : "(id) - (surveyId)"
    User |o--o{ RetentionNotice : "(id) - (userId)"
    Survey ||--o| RetentionSurveyRestore : "(id) - (surveyId)"
    Survey ||--o{ SurveyInvite : "(id) - (surveyId)"
    Workspace ||--o{ SurveyInvite : "(id) - (workspaceId)"
    Contact |o--o{ SurveyInvite : "(id) - (contactId)"
    Workflow |o--o{ SurveyInvite : "(id) - (workflowId)"
    Distribution |o--o{ SurveyInvite : "(id) - (distributionId)"
    Survey ||--o| SurveyPreviewLink : "(id) - (surveyId)"
    Survey ||--o{ Display : "(id) - (surveyId)"
    Contact |o--o{ Display : "(id) - (contactId)"
    Distribution |o--o{ Display : "(id) - (distributionId)"
    Survey ||--o{ SurveyTrigger : "(id) - (surveyId)"
    ActionClass ||--o{ SurveyTrigger : "(id) - (actionClassId)"
    ContactAttributeKey ||--o{ SurveyAttributeFilter : "(id) - (attributeKeyId)"
    Survey ||--o{ SurveyAttributeFilter : "(id) - (surveyId)"
    Survey ||--o{ SurveyFollowUp : "(id) - (surveyId)"
    Workspace ||--o{ ActionClass : "(id) - (workspaceId)"
    Workspace ||--o{ Language : "(id) - (workspaceId)"
    Language ||--o{ SurveyLanguage : "(id) - (languageId)"
    Survey ||--o{ SurveyLanguage : "(id) - (surveyId)"
    Workspace ||--o{ Survey : "(id) - (workspaceId)"
    User |o--o{ Survey : "(id) - (createdBy)"
    User |o--o{ Survey : "(id) - (ownerId)"
    Segment |o--o{ Survey : "(id) - (segmentId)"
    BrandKit ||--o{ Survey : "(id) - (brandKitId)"
    Survey ||--o{ SurveyTeamCollaborator : "(id) - (surveyId)"
    WorkspaceTeam ||--o{ SurveyTeamCollaborator : "(workspaceId) - (workspaceId)"
    Survey ||--o{ SurveyUserCollaborator : "(id) - (surveyId)"
    User ||--o{ SurveyUserCollaborator : "(id) - (userId)"
    Survey ||--o{ SurveyQuota : "(id) - (surveyId)"
    Response ||--o{ ResponseQuotaLink : "(id) - (responseId)"
    SurveyQuota ||--o{ ResponseQuotaLink : "(id) - (quotaId)"
    FeedbackDirectory ||--o| TaxonomyContextDelivery : "(id) - (feedbackDirectoryId)"
    Workspace ||--o{ Webhook : "(id) - (workspaceId)"
    Workspace ||--o{ Workflow : "(id) - (workspaceId)"
    User |o--o{ Workflow : "(id) - (createdBy)"
    Workflow ||--o{ WorkflowVersion : "(id) - (workflowId)"
    User |o--o{ WorkflowVersion : "(id) - (publishedBy)"
    Workflow ||--o{ WorkflowRun : "(id) - (workflowId)"
    Workspace ||--o{ WorkflowRun : "(id) - (workspaceId)"
    WorkflowVersion |o--o{ WorkflowRun : "(id) - (workflowVersionId)"
    Response |o--o{ WorkflowRun : "(id) - (responseId)"
    Workflow ||--o| WorkflowSchedule : "(id) - (workflowId)"
    Workspace ||--o{ WorkflowSchedule : "(id) - (workspaceId)"
    WorkflowRun |o--o{ WorkflowSchedule : "(id) - (lastRunId)"
    Workflow ||--o{ WorkflowSample : "(id) - (workflowId)"
    WorkflowRun ||--o{ WorkflowRunLog : "(id) - (runId)"
    Workflow ||--o{ WorkflowSecret : "(id) - (workflowId)"
    Organization ||--o{ Workspace : "(id) - (organizationId)"
    KnowledgeGraph ||--o{ Workspace : "(id) - (knowledgeGraphId)"
    ContactDirectory |o--o{ Workspace : "(id) - (contactDirectoryId)"
    BrandKit ||--o{ Workspace : "(id) - (defaultBrandKitId)"
    Organization ||--o{ Team : "(id) - (organizationId)"
    Team ||--o{ TeamDashboard : "(id) - (teamId)"
    Dashboard ||--o{ TeamDashboard : "(id) - (dashboardId)"
    Team ||--o{ TeamUser : "(id) - (teamId)"
    User ||--o{ TeamUser : "(id) - (userId)"
    Workspace ||--o{ WorkspaceTeam : "(id) - (workspaceId)"
    Team ||--o{ WorkspaceTeam : "(id) - (teamId)"
    ApiKey {
        string id PK
        datetime createdAt
        string createdBy FK
        datetime lastUsedAt
        string label
        string hashedKey
        string lookupHash UK
        string organizationId FK
        json organizationAccess "[OrganizationAccess]"
    }
    ApiKeyWorkspace {
        string id PK
        datetime createdAt
        datetime updatedAt
        string apiKeyId FK, UK
        string workspaceId FK, UK
        apikeypermission permission
    }
    Account {
        string id PK
        datetime createdAt
        datetime updatedAt
        string userId FK
        string type
        string provider UK
        string providerAccountId UK
        string access_token
        string refresh_token
        int expires_at
        int ext_expires_in
        string token_type
        string scope
        string id_token
        string session_state
        string password
        datetime accessTokenExpiresAt
        datetime refreshTokenExpiresAt
        string issuer UK "Better Auth 1.7.0 (ENG-2343): the account's identity namespace. 1.7.0 keyed accounts on (issuer, accountId) and filtered every lookup on it — findAccountByKey, findAccountOwnerByKey, findCredentialAccount and updatePassword — so on 1.7.0 a null here locks the user out. 1.7.3 dropped the field and 1.7.7 keys accounts on (provider, providerAccountId) again (ENG-3880). We keep writing it (see `account.create.before` in better-auth-hooks.ts) so a rollback to 1.7.0 still finds every row; drop it once that rollback is off the table.  NULLABLE on purpose. A NOT NULL column would fail every INSERT from a 1.6 pod still serving during a rolling deploy. The migration backfills every existing row; see the migration SQL for the value derivation."
    }
    Session {
        string id PK
        datetime createdAt
        datetime updatedAt
        string sessionToken UK
        string userId FK
        datetime expires
        string ipAddress
        string userAgent
    }
    VerificationToken {
        string identifier UK
        string token UK
        datetime expires
    }
    TwoFactor {
        string id PK
        string secret
        string backupCodes
        string userId FK, UK
        boolean verified
        int failedVerificationCount "Better Auth 1.6.23+ two-factor brute-force lockout: consecutive failed verification attempts."
        datetime lockedUntil "Better Auth 1.6.23+ two-factor brute-force lockout: set once failedVerificationCount trips the limit."
        int lastAcceptedStep "Formbricks (ENG-7599, ADR 0065): the TOTP time step (Unix time / 30 s) of the last authenticator code accepted, claimed in the verify hook so the same code can't be used twice. Not a Better Auth field."
    }
    jwks {
        string id PK
        string publicKey
        string privateKey
        datetime createdAt
        datetime expiresAt
        string alg "Better Auth 1.7 (ENG-2343): the JWS algorithm this key signs with, so a keyring can hold more than one alg and `getLatestKeyByAlg` can pick the right key per resource.  NOT optional upstream in practice, despite being declared `required: false`: `createJwk` always puts `alg` in the row it writes (defaulting to EdDSA), so without this column every key mint is rejected by Prisma as an unknown argument — which breaks JWT signing, and with it the whole MCP OAuth flow, on any deployment that has yet to mint a key. Nullable because rows written before 1.7 have no value; upstream reads treat `alg: null` as the configured default alg, so existing keys keep working untouched."
        string crv "Better Auth 1.7 (ENG-2343): the curve for EC/OKP keys. Written whenever it can be derived from the generated key, which it can for the default EdDSA/Ed25519 config we run, so it is on the same always-written path as `alg` above."
    }
    PasswordResetToken {
        string id PK
        datetime createdAt
        datetime updatedAt
        string tokenHash UK
        datetime expiresAt
        string userId FK, UK
    }
    User {
        string id PK
        datetime createdAt
        datetime updatedAt
        string name
        string email UK
        boolean emailVerified
        string twoFactorSecret
        boolean twoFactorEnabled
        string backupCodes
        string password
        identityprovider identityProvider
        string identityProviderAccountId
        string groupId
        json notificationSettings "[UserNotificationSettings]"
        string locale "[Locale]"
        datetime lastLoginAt
        boolean isActive
        datetime reactivatedAt "When an admin last reactivated this user. Restarts the members retention clock (ENG-3713) without touching `lastLoginAt`, which the member list, usage counts and APIs report as a real sign-in."
        datetime lastActiveAt "When the user last completed a sign-in (`lastActivePlugin`, after any second factor) or renewed a session (Better Auth `databaseHooks.session.update`), on the database clock and never moved backwards. The members retention clock reads it: sessions are deleted on sign-out and expiry, so their own timestamps can't serve as a record of activity."
        bootstrapadminmarker isBootstrapAdmin UK
    }
    InstanceSetup {
        string id PK
        datetime completedAt
    }
    InstanceSetupToken {
        string id PK
        string encryptedToken
        datetime createdAt
    }
    AuthzedProjectionScopeState {
        string scope PK
        datetime readyAt
        string readyBy
        datetime updatedAt
    }
    AuthzedProjectionOutbox {
        string id PK
        string targetType
        string primaryId
        string secondaryId
        boolean isRevocation
        int attempts "Total delivery attempts. Drives the retry backoff and reports how hard delivery was tried."
        int permanentFailures "Non-retryable failures attributable to this event alone. The only input to dead-lettering, so that a SpiceDB outage of any duration cannot dead-letter events that were never the problem."
        datetime availableAt
        datetime leasedAt
        datetime leaseExpiresAt
        string leaseOwner
        datetime processedAt
        datetime deadLetteredAt
        datetime lastAttemptAt
        string lastErrorCode
        datetime createdAt
        datetime updatedAt
    }
    BrandKit {
        string id PK
        datetime createdAt
        datetime updatedAt
        string name UK
        string organizationId FK, UK
        json styling "[Styling] The theme, in the workspace styling shape. `allowStyleOverwrite` is the kit's #quot;Allow survey-level styling#quot; lock: false locks the kit, which then ignores Survey-level styling."
        json logo "[Logo] The kit's logo. null = none."
        json customCss "[CustomCssStored] The kit's custom CSS, light and dark, written only by the shared save service."
        json customCssPrevious "[CustomCssStored] The one recoverable previous CSS revision, source included."
        string faviconUrl "Favicon URL for link surveys (ENG-7667). The upgrade copies the organization's whitelabel favicon."
        string linkPreviewImageUrl "Link preview (Open Graph) image URL (ENG-7667). A survey's own preview image wins over it."
        brandkitlogoplacement logoPlacement "Where link surveys show the logo (ENG-7668). Upgraded kits keep today's position, top left."
        json email "The kit's email style (ADR 0099), as `ZBrandKitEmailStyle` in apps/web: only the fields an owner set (logo, six colors, footer HTML). null or an absent field = follow the kit's survey style."
        brandkitavailability availability "All workspaces, or only the workspaces in `workspaces` (the `McpGrant` pattern)."
    }
    BrandKitWorkspace {
        string brandKitId PK, FK
        string workspaceId PK, FK
    }
    BrandKitRetainedFile {
        string storageKey PK "The object key as the storage route reads it: `{workspace or environment id}/public/{file name}`."
        string brandKitId PK, FK
    }
    Chart {
        string id PK
        datetime createdAt
        datetime updatedAt
        string name UK
        charttype type
        string workspaceId FK, UK
        json query "[ChartQuery] - Cube.js query configuration"
        json config "[ChartConfig] - Visualization configuration (colors, labels, formatting)"
        string createdBy FK
        string feedbackDirectoryId FK
    }
    ContactAttribute {
        string id PK
        datetime createdAt
        datetime updatedAt
        string attributeKeyId FK, UK
        string contactId FK, UK
        string value
        float valueNumber
        datetime valueDate
    }
    ContactAttributeKey {
        string id PK
        datetime createdAt
        datetime updatedAt
        boolean isUnique
        string key UK
        string name
        string description
        contactattributetype type
        contactattributedatatype dataType
        string workspaceId FK, UK
        string directoryId FK, UK
    }
    Contact {
        string id PK
        datetime createdAt
        datetime updatedAt
        string workspaceId FK
        string directoryId FK
    }
    Segment {
        string id PK
        datetime createdAt
        datetime updatedAt
        string title UK
        string description
        boolean isPrivate
        json filters "[SegmentFilter]"
        string workspaceId FK, UK
        string directoryId FK, UK
    }
    ContactDirectory {
        string id PK
        datetime createdAt
        datetime updatedAt
        string name UK
        contactdirectorymatchingkey matchingKey
        boolean isArchived
        string organizationId FK, UK
    }
    Creative {
        string id PK, UK
        datetime createdAt
        datetime updatedAt
        string name
        creativetype type
        creativestatus status
        datetime publishedAt
        datetime archivedAt
        string workspaceId FK, UK
        string createdBy FK
        json content
        json styling
        string surveyId FK
        string linkUrl
        string brandKitId FK
        string popupId FK
        int delaySeconds
        creativeshowon showOn
        json showConditions
        float displayPercentage
        datetime startAt
        datetime endAt
        boolean autoSelectLanguage
    }
    CreativeDailyStat {
        string creativeId PK, FK
        datetime date PK "UTC day."
        creativedevicetype deviceType PK
        int impressions
        int clicks
    }
    CreativeDailyPageStat {
        string creativeId PK, FK
        datetime date PK "UTC day."
        string page PK "Host + path, without query string or hash, or `(other)`."
        int impressions
        int clicks
    }
    CreativeTrigger {
        string id PK
        datetime createdAt
        datetime updatedAt
        string creativeId FK, UK
        string actionClassId FK, UK
    }
    CreativeLanguage {
        string languageId PK, FK
        string creativeId PK, FK
        boolean default
        boolean enabled
    }
    EmbeddedFieldLabel {
        string id PK
        datetime createdAt
        datetime updatedAt
        string workspaceId FK, UK
        string key UK
        string label
    }
    Dashboard {
        string id PK
        datetime createdAt
        datetime updatedAt
        string name UK
        string workspaceId FK, UK
        string createdBy FK
        json filters
    }
    DashboardPage {
        string id PK
        datetime createdAt
        datetime updatedAt
        string dashboardId FK
        string name
        int order
        boolean teamLimited
    }
    DashboardPageTeam {
        datetime createdAt
        string pageId PK, FK
        string teamId PK, FK
    }
    DashboardWidget {
        string id PK
        datetime createdAt
        datetime updatedAt
        string dashboardId FK
        string pageId FK, UK
        dashboardwidgetkind kind
        string chartId FK, UK
        json content "[DashboardWidgetContent]"
        json layout "[WidgetLayout] - Grid layout: { x, y, w, h }"
        int order
    }
    DataMigration {
        string id PK
        datetime startedAt
        datetime finishedAt
        string name UK
        datamigrationstatus status
    }
    OnlineUpgradeState {
        string release PK
        string targetImage
        string phase
        string[] completedPhases
        string surveyCursor
        bigint surveyCount
        datetime baselineCompletedAt
        datetime forwardOnlyAt
        datetime queuePausedAt
        datetime queuePauseDeadlineAt
        datetime queueResumedAt
        datetime activatedAt
        datetime updatedAt
    }
    DeletionCleanup {
        string id PK
        datetime createdAt
        datetime updatedAt
        deletioncleanupkind kind
        string organizationId "Scoping and logs. Not foreign keys: the rows they name are usually gone already."
        string workspaceId "Set for every kind but `hubTenant`, which outlives the organisation's workspaces (the table's CHECK)."
        string surveyId "Set for every kind but `hubTenant` (the table's CHECK)."
        string[] tenantIds "Hub kinds: the organisation's feedback directories, read inside the delete's transaction. `hubTenant`: exactly one."
        string[] responseIds "`hubResponses`: the deleted responses whose records go. `hubResponseOutcome`: exactly one live response."
        string[] fileKeys "`storageFiles`: the object keys or URLs to delete."
        int attempts
        datetime nextAttemptAt "Not drained before this, so a late pipeline write can't slip in behind a survey's cleanup."
        string lastError "The last failure: a short code and message, never record or file content."
    }
    Distribution {
        string id PK
        datetime createdAt
        datetime updatedAt
        string name
        distributiontype type
        distributionstatus status
        boolean isSurveyLink
        string surveyId FK
        string workspaceId FK
        distributionaccess access
        string pin
        boolean isVerifyEmailEnabled
        json recaptcha "[SurveyRecaptcha]"
        json metadata "[SurveyLinkMetadata]"
        string slug UK
        json config
    }
    EmbeddedData {
        string id PK, UK
        datetime createdAt
        datetime updatedAt
        string key UK
        string name
        string description
        embeddeddatasource source
        embeddeddatatype dataType
        json defaultValue "[EmbeddedDataDefaultValue]"
        boolean locked
        string surveyId FK
        string workspaceId FK, UK
    }
    SurveyEmbeddedData {
        string id PK
        string workspaceId FK
        string surveyId FK, UK
        string embeddedDataId FK, UK
        string storageKey UK
        int order
    }
    FeedbackDirectory {
        string id PK
        datetime createdAt
        datetime updatedAt
        string name UK
        boolean isArchived
        string organizationId FK, UK
        string knowledgeGraphId FK "Retained when the dataset loses its last workspace; defaults only on creation."
        dashboardvieweraccessjoin viewerAccessJoin "How the Dashboard Viewer access conditions combine: every one (#quot;all#quot;) or at least one (#quot;any#quot;)."
    }
    FeedbackDirectoryViewerCondition {
        string id PK
        datetime createdAt
        string feedbackDirectoryId FK
        string field
        string attributeKeyId FK
        int order
    }
    FeedbackDirectoryWorkspace {
        datetime createdAt
        datetime updatedAt
        string feedbackDirectoryId PK, FK
        string workspaceId PK, FK
    }
    FeedbackSource {
        string id PK, UK
        datetime createdAt
        datetime updatedAt
        string name UK
        feedbacksourcetype type
        feedbacksourcestatus status
        feedbacksourceimportmode importMode "Defaults to completedOnly so a new source agrees with the live ingestion path, which only fires on responseFinished. Existing rows take the default; nothing is re-imported."
        feedbacksourceelementscope elementScope
        string workspaceId FK, UK
        string feedbackDirectoryId FK
        datetime lastSyncAt
        string createdBy FK
    }
    FeedbackSourceSurveyScope {
        string workspaceId PK, FK
        string feedbackSourceId PK, FK
        string surveyId PK, FK
        feedbacksourceelementscope elementScope
    }
    FeedbackSourceFormbricksMapping {
        string id PK
        datetime createdAt
        string feedbackSourceId FK, UK
        string workspaceId FK, UK
        string surveyId FK, UK
        string elementId UK
        hubfieldtype hubFieldType
        string customFieldLabel
    }
    FeedbackSourceFieldMapping {
        string id PK
        datetime createdAt
        string feedbackSourceId FK, UK
        string workspaceId FK, UK
        string sourceFieldId UK
        string targetFieldId UK
        string staticValue
    }
    Integration {
        string id PK
        integrationtype type UK
        json config "[IntegrationConfig]"
        string workspaceId FK, UK
    }
    KnowledgeGraph {
        string id PK, UK
        datetime createdAt
        datetime updatedAt
        string organizationId FK, UK
        string name UK
        int revision
        json document
        boolean isDefault
        string creationKey UK
        string creationHash
        datetime archivedAt
    }
    KnowledgeGraphRevision {
        string graphId PK, FK
        int revision PK
        datetime createdAt
        json document
    }
    McpGrant {
        string id PK
        datetime createdAt
        datetime updatedAt
        string userId FK, UK
        string clientId FK, UK
        mcpgrantaccess access "Which organizations and workspaces the grant reaches (ENG-7153): All access, only the organizations in `organizations` (and every workspace in them, later ones included), or only the workspaces in `workspaces`. Enforced in SpiceDB through `can()` (ADR-0042); a value no row backs reaches nothing."
        json permissions "The access level per permission of `apps/web/modules/mcp/permissions.ts`: `{ #quot;surveys#quot;: #quot;write#quot; }`. A permission that is absent has No access."
    }
    McpGrantOrganization {
        string grantId PK, FK
        string organizationId PK, FK
    }
    McpGrantWorkspace {
        string grantId PK, FK
        string workspaceId PK, FK
    }
    oauthClient {
        string id PK
        string clientId UK
        string clientSecret
        boolean disabled
        boolean skipConsent
        boolean enableEndSession
        string subjectType
        string[] scopes
        string userId FK
        datetime createdAt
        datetime updatedAt
        string name
        string uri
        string icon
        string[] contacts
        string tos
        string policy
        string softwareId
        string softwareVersion
        string softwareStatement
        string[] redirectUris
        string[] postLogoutRedirectUris
        string tokenEndpointAuthMethod
        string[] grantTypes
        string[] responseTypes
        boolean public "Unwritten by Better Auth 1.7 (it dropped both from its schema), kept deliberately: they are nullable, so keeping them makes the 1.7 migration purely additive and a rollback to 1.6 needs no down-migration. Drop them in a separate cleanup after a bake period."
        string type
        boolean requirePKCE
        string referenceId
        json metadata
        string clientDiscoveryId "Better Auth 1.7 (ENG-2343)."
        string[] clientCredentialsScopes
        string backchannelLogoutUri
        boolean backchannelLogoutSessionRequired
        string applicationType
        string jwks
        string jwksUri
        boolean dpopBoundAccessTokens
    }
    oauthAccessToken {
        string id PK
        string token UK
        string clientId FK
        string sessionId FK
        string userId FK
        string referenceId
        string refreshId FK
        datetime expiresAt
        datetime createdAt
        string[] scopes
        string authorizationCodeId "Better Auth 1.7 (ENG-2343). `resources` is the RFC 8707 resource set the grant approved — the binding this whole upgrade exists to get (GHSA-p2fr-6hmx-4528)."
        string[] resources
        string[] requestedUserInfoClaims
        datetime revoked
        json confirmation
    }
    oauthRefreshToken {
        string id PK
        string token UK
        string clientId FK
        string sessionId FK
        string userId FK
        string referenceId
        datetime expiresAt
        datetime createdAt
        datetime revoked
        datetime authTime
        string[] scopes
        string authorizationCodeId "Better Auth 1.7 (ENG-2343). `resources` carries the full original grant so a refresh can narrow the resource set but never widen it."
        string[] resources
        string[] requestedUserInfoClaims
        datetime rotatedAt
        string rotationReplayResponse
        datetime rotationReplayExpiresAt
        json confirmation
    }
    oauthConsent {
        string id PK
        string clientId FK
        string userId FK
        string referenceId
        string[] scopes
        datetime createdAt
        datetime updatedAt
        string[] resources "Better Auth 1.7 (ENG-2343). /authorize compares the requested resources against these; without them every pre-existing connection is forced back through the consent screen."
        string[] requestedUserInfoClaims
    }
    oauthResource {
        string id PK
        string identifier UK
        string name
        int accessTokenTtl
        int refreshTokenTtl
        string signingAlgorithm
        string signingKeyId
        string[] allowedScopes
        json customClaims
        boolean dpopBoundAccessTokensRequired
        boolean disabled
        datetime createdAt
        datetime updatedAt
        int policyVersion
        json metadata
    }
    oauthClientResource {
        string id PK
        string clientId FK, UK
        string resourceId FK, UK
        json metadata
        datetime createdAt
    }
    oauthClientAssertion {
        string id PK
        datetime expiresAt
    }
    Organization {
        string id PK
        datetime createdAt
        datetime updatedAt
        string name
        json whitelabel "[OrganizationWhitelabel]"
        boolean isAISmartToolsEnabled
        string displayTimeZone
        boolean linkSurveyBranding "Whether link and in-app surveys show the #quot;Powered by Formbricks#quot; badge. Hiding it needs the remove-branding licence. Replaces the workspace columns of the same name, kept for one release."
        boolean inAppSurveyBranding
        boolean emailBranding "Respondent email branding; hiding it requires the remove-branding licence (ADR 0098)."
        string defaultBrandKitId FK, UK
    }
    OrganizationBilling {
        string organizationId PK, FK
        string stripeCustomerId UK
        json limits "[OrganizationBillingPlanLimits]"
        datetime usageCycleAnchor
        json stripe "[OrganizationStripeBilling]"
        datetime createdAt
        datetime updatedAt
    }
    OrganizationSetupCheckout {
        string checkoutSessionId PK
        string organizationId FK
        datetime createdAt
        string pendingPaymentIntentId "The upgrade payment still waiting for 3D Secure, so a reload shows that step again instead of finalizing the session a second time."
    }
    Membership {
        string organizationId PK, FK
        string userId PK, FK
        boolean accepted
        organizationrole role
    }
    MemberAttributeKey {
        string id PK
        datetime createdAt
        datetime updatedAt
        string organizationId FK, UK
        string key UK
        string label
        string description
    }
    MemberAttributeValue {
        string id PK
        datetime createdAt
        string attributeKeyId FK, UK
        string userId FK, UK
        string organizationId FK
        string value
        string normalizedValue UK
    }
    InviteAttributeValue {
        string id PK
        datetime createdAt
        string inviteId FK, UK
        string attributeKeyId FK, UK
        string value
        string normalizedValue UK
    }
    Invite {
        string id PK
        string email
        string name
        string organizationId FK
        string creatorId FK
        string acceptorId FK
        datetime createdAt
        datetime expiresAt
        organizationrole role
        string[] teamIds
    }
    OutboundEmailAudit {
        string id PK
        datetime createdAt
        datetime updatedAt
        datetime expiresAt
        datetime contentExpiresAt
        string environment
        string emailType
        string trigger
        string actorKind
        string actorUserId
        string configuredByUserId
        string actorUserHash
        string configuredByUserHash
        string organizationId
        string surveyId
        string responseId
        string followUpId
        string workflowId
        string workflowRunId
        string inviteId
        string recipientMac
        string sesMessageHash
        string snapshotKey
        string snapshotSha256
        string status
        datetime statusRecordedAt
        boolean auditGap
        datetime erasureRequestedAt
        datetime erasedAt
        datetime contentDeleteRetryAt
        int contentDeleteFailures
    }
    OutboundEmailAuditErasureIntent {
        string id PK
        string userId
        string userHash
        string recipientMac
        datetime createdAt
        datetime activatedAt
        datetime checkedAt
        datetime expiresAt
    }
    Response {
        string id PK
        datetime createdAt
        datetime updatedAt
        boolean finished
        string surveyId FK, UK
        string contactId FK
        string endingId
        json data "[ResponseData]"
        json variables "[ResponseVariables]"
        json ttc "[ResponseTtc]"
        json meta "[ResponseMeta]"
        json ingestFlags "Why a value in `data` will not read back as its declared Embedded Data type — a failed coercion or a truncated oversize value (ENG-1845). Server-computed on every ingest and never accepted from the client. Null means no ingest boundary has written it, which is not the same claim as an empty list: without this column a wrong-typed value is indistinguishable from an absent one, and surfacing that in the UI (v2) would have nothing to read. [ResponseIngestFlags]"
        json calBookings "What the Cal.com elements reported when the respondent booked, `{ [Question ID]: booking }`. `data` keeps the string #quot;booked#quot; for those questions, so this column is purely additive: it is omitted from every read without a `select` (`PRISMA_GLOBAL_OMIT`), and only the webhook body (as `calBookingsByQuestionId`) and `/api/v3/responses` read it. Server-derived from the incoming `data`, never accepted as a field of its own. [ResponseCalBookings]"
        responseoutcome outcome "A reviewer's verdict on the response; null means none. `lowQuality` hides it from the Analysis export by default and from Feedback Records, and nothing else: it is never deleted and every count, list, webhook and integration still includes it (ENG-6780)."
        json notShown "What the respondent was not shown (ENG-6936, ADR 0029): the blocks and elements a show-if kept from them, and per element its options, matrix rows and columns, by stable ids. Written by the survey while they answer; null means unknown (older responses and bundles), read as before. Omitted from reads without a `select` (PRISMA_GLOBAL_OMIT), so it never reaches a v1/v2 payload, webhook or integration. [ResponseNotShown]"
        json contactAttributes "[ResponseContactAttributes]"
        string singleUseId UK
        string language
        string displayId FK, UK
        string inviteId FK, UK "The survey invite whose link created this response (ADR 0094). Set only by the server, never from API or browser input. Unique, so an invite is answered once; the response goes when its invite does. Omitted from reads without a `select` (PRISMA_GLOBAL_OMIT): no response payload carries it yet. Its unique index is built concurrently in a migration of its own."
        string distributionId FK "The distribution whose link the response came through (ADR 0113). Set by the server after it checks the distribution; null on app surveys, and on a link survey's responses from before the backfill, which count under its Survey link. `NoAction` blocks deleting a distribution that has responses, but, checked at the end of the statement, lets a survey or workspace delete remove both. Omitted from reads without a `select` (PRISMA_GLOBAL_OMIT). Its index is in ONLINE_INDEXES."
    }
    Tag {
        string id PK
        datetime createdAt
        datetime updatedAt
        string name UK
        string workspaceId FK, UK
    }
    TagsOnResponses {
        string responseId PK, FK
        string tagId PK, FK
    }
    AttachmentExport {
        string id PK
        datetime createdAt
        datetime updatedAt
        string surveyId FK
        string workspaceId FK
        string requestedById FK
        attachmentexportstatus status
        json filterCriteria "The response filter at request time, a `TResponseFilterCriteria`; null exports every response."
        string timeZone "IANA zone the archive's folder names are stamped in: the org's display zone at request time."
        int dispatchCount "Bumped on every enqueue and part of the job id, so a re-dispatch never dedupes against a job an older pod dropped as unknown during a rolling upgrade."
        int fileCount "The pre-flight's counts, shown while the archive builds."
        int responseCount
        int includedFileCount "What the archive actually holds, once built."
        bigint totalBytes
        boolean truncated
        string storageKey
        string errorCode "A short code (`stale`, `storage_upload_failed`, …), never a message or file name."
        datetime startedAt
        datetime finishedAt
        datetime expiresAt
    }
    RetentionPolicy {
        string id PK
        datetime createdAt
        datetime updatedAt
        string organizationId FK, UK
        retentionentity entity UK
        boolean enabled
        datetime enabledAt "When the current configuration took effect: the policy was switched on or unpaused, or changed in a way that could bring an action earlier (a shorter period or warning, different conditions). Lengthening does not move it. The warning always runs in full from here, so no change can delete data on the night it is made (ENG-3614). Also the clock for members with no recorded sign-in."
        int warnDays "How long before the action the notice goes out. The action never runs before the notice has been out for this long, so the warning always runs in full."
        int periodDays "The period, counted from the target's clock, after which the policy acts: responses are deleted, surveys archived (the archive purge deletes them 30 days later), members deactivated."
        retentionsurveycondition[] conditions "Surveys policy only."
        datetime deferredAt "The last night the sweep's time ran out before it reached this policy's organisation, licensed. The organisation was due and the sweep was running, so it counts as reached for the gap that restarts the warning (`RETENTION_SWEEP_GAP_MS`): a backlog of organisations never restarts warnings."
        string updatedById FK
    }
    RetentionExemption {
        string id PK
        datetime createdAt
        string organizationId FK
        retentionentity entity
        string surveyId FK
        datetime until
        retentionexemptionsource source
        string reason "Required for `manual`, absent for `restore` (`RetentionExemption_reason_check`)."
        string createdById FK
        datetime revokedAt
        string revokedById FK
    }
    RetentionRun {
        string id PK
        string organizationId FK
        retentionentity entity
        retentionrunkind kind
        datetime startedAt
        datetime finishedAt
        int notifiedCount
        int archivedCount "Archived surveys, or deactivated members."
        int deletedCount "Deleted responses, or, on a purge run, deleted surveys."
        int skippedCount
        boolean hasChanges "False when the run changed nothing. History hides those by default."
        string scanCursor "Where the run's scan of candidates stopped for want of time, so the next run resumes there instead of rescanning the same first targets every night. Null when the scan reached the end."
    }
    RetentionRunItem {
        string id PK
        string runId FK
        retentiontargettype targetType
        string targetId
        string targetName
        retentionrunitemaction action
        int count "1, except for grouped response deletions, where it is the number of responses deleted."
        string recipient "Who was emailed, for `notified` rows."
        retentionskipreason skipReason
    }
    RetentionNotice {
        string id PK
        string organizationId FK, UK
        retentionentity entity UK
        string surveyId FK, UK
        string userId FK, UK
        datetime sentAt "When the notice was claimed for sending. A claim that never got delivered can be taken over."
        datetime deliveredAt "When the notice was handed to the mail transport, or recorded without one (no SMTP). The warning only counts from a delivered notice, so a crash between claim and send can't let the action run without it."
        boolean emailSent "Whether an email actually went out. False when SMTP isn't configured."
        string claimToken "Set by each claim; delivery is recorded only for the claim that sent the email, so a slow sender can't mark a newer claim delivered."
        datetime clockAt "The target's clock the notice was computed for (surveys and members). A notice counts only while the target's clock is still this one, so activity between the sweep's read and its claim voids it. Null for the responses reminder, which is sent once per survey and follows no one clock, and for a survey notice voided for good: a person deleted or moved one of its responses, or the responses policy's deletion left it computed for another clock (see `NOTICE_FOLLOWS_CLOCK`)."
    }
    RetentionSurveyRestore {
        string surveyId PK, FK
        datetime restoredAt
    }
    SurveyInvite {
        string id PK
        datetime createdAt
        datetime updatedAt
        string surveyId FK, UK
        string workspaceId FK
        string tokenHash UK
        string tokenEncrypted
        json embeddedData "[SurveyInviteEmbeddedData]"
        string contactId FK
        string externalReference UK
        datetime expiresAt
        datetime openedAt
        datetime startedAt
        datetime completedAt
        datetime revokedAt
        surveyinvitestatus status
        surveyinvitesource source
        string workflowId FK
        string distributionId FK
    }
    SurveyPreviewLink {
        string surveyId PK, FK
        datetime createdAt
        datetime updatedAt
        boolean enabled
        string tokenHash UK
        string tokenEncrypted
    }
    Display {
        string id PK
        datetime createdAt
        datetime updatedAt
        string surveyId FK
        string contactId FK
        string creativeId
        string distributionId FK
        string source "The `source` link parameter of the link that showed the survey, kept only with a distribution: a Social post's network, so its opens split by network like its responses (`meta.source`). Null on opens from before it was kept. Omitted from reads without a `select` (PRISMA_GLOBAL_OMIT)."
    }
    SurveyTrigger {
        string id PK
        datetime createdAt
        datetime updatedAt
        string surveyId FK, UK
        string actionClassId FK, UK
    }
    SurveyAttributeFilter {
        string id PK
        datetime createdAt
        datetime updatedAt
        string attributeKeyId FK, UK
        string surveyId FK, UK
        surveyattributefiltercondition condition
        string value
    }
    SurveyFollowUp {
        string id PK
        datetime createdAt
        datetime updatedAt
        string surveyId FK
        string name
        json trigger "[SurveyFollowUpTrigger]"
        json action "[SurveyFollowUpAction]"
    }
    ActionClass {
        string id PK
        datetime createdAt
        datetime updatedAt
        string name UK
        string description
        actiontype type
        string key UK
        json noCodeConfig "[ActionClassNoCodeConfig]"
        string workspaceId FK, UK
    }
    Language {
        string id PK
        datetime createdAt
        datetime updatedAt
        string code UK
        string alias
        string workspaceId FK, UK
    }
    SurveyLanguage {
        string languageId PK, FK
        string surveyId PK, FK
        boolean default
        boolean enabled
    }
    Survey {
        json hiddenFields "[SurveyHiddenFields]"
        json variables "[SurveyVariables]"
        boolean ownershipInitialized
        string id PK, UK
        datetime createdAt
        datetime updatedAt
        string name
        string redirectUrl
        surveytype type
        string workspaceId FK, UK
        string createdBy FK
        surveyvisibility visibility "ENG-3282: authorization facts, projected into SpiceDB by the survey outbox trigger. `ownerId` is the durable ownership source; `createdBy` stays pure attribution and is never rewritten."
        string ownerId FK
        int visibilityVersion "Incremented by every accepted visibility change; fences projection work. An INSERT starts at 0 with `visibilityProjectedVersion` -1 (the `survey_visibility_pending` trigger): the initial projection, decided from PostgreSQL facts until the projector acknowledges it."
        int visibilityProjectedVersion "The `visibilityVersion` SpiceDB last acknowledged; -1 while none ever was."
        boolean visibilityPending "#quot;visibilityVersion#quot; <> #quot;visibilityProjectedVersion#quot;, kept by the `survey_visibility_pending` trigger (a BEFORE trigger overrides whatever an INSERT or UPDATE supplies). Read-only: never put it in create/update data."
        datetime visibilityChangedAt
        string visibilityChangedById
        int highestQuestionNumber
        surveystatus status
        json welcomeCard "[SurveyWelcomeCard]"
        json questions "[SurveyQuestions]"
        json[] blocks "[SurveyBlocks]"
        json[] endings "[SurveyEnding]"
        displayoptions displayOption
        int recontactDays
        int displayLimit
        json inlineTriggers "[SurveyInlineTriggers]"
        int autoClose
        boolean keepEndingCardOpen
        int autoComplete
        int delay
        datetime publishOn
        datetime closeOn
        datetime archivedAt
        datetime purgingAt
        json surveyClosedMessage "[SurveyClosedMessage]"
        string segmentId FK
        json workspaceOverwrites "[SurveyWorkspaceOverwrites]"
        json styling "[SurveyStyling] Survey-level styling (GLOSSARY): applies only while the survey's brand kit allows it (ADR-0067). A locked kit ignores it without deleting it."
        string brandKitId FK
        json singleUse "[SurveySingleUse]"
        boolean isVerifyEmailEnabled
        boolean isBackButtonHidden
        boolean isAutoProgressingEnabled
        boolean isCaptureIpEnabled
        boolean isAnonymizeResponsesEnabled
        string pin
        decimal displayPercentage
        boolean showLanguageSwitch
        boolean autoSelectLanguage "Open the survey in the respondent's browser language when it matches an enabled survey language. Null on surveys that predate the setting, which reads as off."
        json recaptcha "[SurveyRecaptcha]"
        json metadata "[SurveyLinkMetadata]"
        string slug UK
        string customHeadScripts
        surveyscriptmode customHeadScriptsMode
        json customCss "[CustomCssStored] Survey custom CSS (ENG-2949): source plus trusted compiled output, written only by the shared custom CSS save service. null = no survey CSS. Kept outside `styling` (M2.07)."
        json showConditions "[SurveyShowConditions] App surveys: conditions checked in the browser when a trigger fires (ENG-3873). null = no conditions, which is what every existing survey keeps."
        json startLogic "[SurveyStartLogic] Rules before the first question (ENG-6932): block-rule format, run by the survey on load. null = none, which is what every existing survey keeps."
    }
    SurveyTeamCollaborator {
        datetime createdAt
        datetime updatedAt
        string surveyId PK, FK
        string workspaceId FK
        string teamId PK, FK
        surveycollaboratorpermission permission
    }
    SurveyUserCollaborator {
        datetime createdAt
        datetime updatedAt
        string surveyId PK, FK
        string workspaceId FK
        string userId PK, FK
        surveycollaboratorpermission permission
    }
    SurveyQuota {
        string id PK
        datetime createdAt
        datetime updatedAt
        string surveyId FK, UK
        string name UK
        int limit
        json logic "[SurveyQuotaLogic]"
        surveyquotaaction action
        string endingCardId
        boolean countPartialSubmissions
        int screenedInCount "The quota's screened-in links whose response counts (`countPartialSubmissions`, or a finished response), maintained on screening and setting changes. Enforcement still counts live links (ENG-3784)."
    }
    ResponseQuotaLink {
        string responseId PK, FK
        string quotaId PK, FK
        responsequotalinkstatus status
    }
    TaxonomyContextDelivery {
        string feedbackDirectoryId PK, FK
        int desiredVersion
        string desiredGraphId
        int desiredGraphRevision
        int appliedVersion
        string appliedGraphId
        int appliedGraphRevision
        string appliedContentHash
        int attempts
        datetime nextAttemptAt
        string leaseToken
        datetime leaseExpiresAt
        string correlationId
        string lastFailureCategory
        datetime createdAt
        datetime updatedAt
    }
    TaxonomyContextDeliveryCursor {
        int id PK
        string lastDatasetId
    }
    Webhook {
        string id PK
        string name
        datetime createdAt
        datetime updatedAt
        string url
        webhooksource source
        string workspaceId FK
        pipelinetriggers[] triggers
        string[] surveyIds
        string secret
    }
    Workflow {
        string id PK, UK
        datetime createdAt
        datetime updatedAt
        string name
        string description
        workflowstatus status
        string workspaceId FK, UK
        string createdBy FK
        json definition "[WorkflowDefinition]"
        string webhookTokenHash "Webhook Secret URL token (ADRs 0048, 0057): SHA-256 hash to check calls, and an encrypted copy so the editor can show the URL again. Never part of the definition, its versions or its copies."
        string webhookTokenEncrypted
    }
    WorkflowVersion {
        string id PK
        string workflowId FK, UK
        string workspaceId FK
        int version UK
        json definition "[WorkflowExecutableDefinition]"
        datetime publishedAt
        string publishedBy FK
    }
    WorkflowRun {
        string id PK
        datetime createdAt
        datetime updatedAt
        string workflowId FK, UK
        string workspaceId FK
        string workflowVersionId FK
        string responseId FK
        workflowrunstatus status
        string triggerType
        string surveyId
        boolean isDryRun
        string idempotencyKey UK
        int attempt
        datetime nextAttemptAt
        datetime lastErrorAt
        json triggerPayload "[WorkflowTriggerRunPayload]"
        json data "[WorkflowRunData]"
        string error
        datetime dispatchedAt
        datetime startedAt
        datetime finishedAt
        string callerIp "The caller's IP for a run started by a Webhook Secret URL call; shown in run detail."
        datetime contentDeletedAt "When the run retention job cleared the run's content (ADR 0044): payload contents, run data, step input, output and errors, the run error and the caller IP. Null while the content is kept."
        int contentRetentionDays "The retention period in days that applied when the content was cleared (#quot;Details deleted after N days#quot;)."
        json testRunDefinition "The draft definition a Test run executed (ADR 0049), so its graph can be drawn after the draft changes. Null for live runs (they point at `workflowVersionId`) and for Test runs saved before it existed. Configuration like a version's definition, not run content: retention leaves it alone. [WorkflowExecutableDefinition]"
    }
    WorkflowSchedule {
        string id PK
        datetime createdAt
        datetime updatedAt
        string workflowId FK, UK
        string workspaceId FK
        datetime nextRunAt "The next scheduled time; moved on by the tick, only from the value it read."
        string lastRunId FK
    }
    WorkflowSample {
        string id PK
        datetime createdAt
        datetime updatedAt
        string workflowId FK, UK
        string workspaceId FK
        string source UK
        json sample "[WorkflowSampleData]"
        datetime lastCalledAt
        string lastCallerIp
    }
    WorkflowRunLog {
        string id PK
        string runId FK, UK
        int sequence
        string stepId UK
        string stepType
        workflowrunlogstatus status
        json input "[WorkflowRunLogInput]"
        json output "[WorkflowRunLogOutput]"
        string error
        datetime startedAt
        datetime finishedAt
    }
    WorkflowSecret {
        string id PK
        datetime createdAt
        datetime updatedAt
        string workflowId FK
        string workspaceId FK
        string value "`symmetricEncrypt` ciphertext (AES-256-GCM). Never logged, never returned."
        string boundOrigin "Origin (scheme, host, port) of the step's URL when the value was set or replaced; the value is only sent there (ADR 0051). Null for a value set before host binding: held to the step's saved URL until it is set again."
    }
    Workspace {
        string id PK
        datetime createdAt
        datetime updatedAt
        string name UK
        string legacyEnvironmentId UK
        string organizationId FK, UK
        string knowledgeGraphId FK "The insert trigger supplies the organization's default for old and new writers."
        json config "[WorkspaceConfig]"
        int recontactDays
        widgetplacement placement
        boolean clickOutsideClose
        surveyoverlay overlay
        string overlayColor "Custom overlay colour (hex, no alpha) and opacity (10-100%). null = the preset for `overlay`."
        int overlayOpacity
        boolean appSetupCompleted
        string customHeadScripts
        string contactDirectoryId FK
        string defaultBrandKitId FK
    }
    Team {
        string id PK
        datetime createdAt
        datetime updatedAt
        string name UK
        string organizationId FK, UK
        boolean dashboardLimited "Whether the team's Dashboard Viewers are limited to `dashboardLimits` (ENG-7469). Set only by the limits write, never by a cascade: a team whose selected dashboards are all deleted stays limited and reaches no dashboard, rather than silently widening to every dashboard (fail closed)."
    }
    TeamDashboard {
        datetime createdAt
        string teamId PK, FK
        string dashboardId PK, FK
    }
    TeamUser {
        datetime createdAt
        datetime updatedAt
        string teamId PK, FK
        string userId PK, FK
        teamuserrole role
    }
    WorkspaceTeam {
        datetime createdAt
        datetime updatedAt
        string workspaceId PK, FK
        string teamId PK, FK
        workspaceteampermission permission
    }
```