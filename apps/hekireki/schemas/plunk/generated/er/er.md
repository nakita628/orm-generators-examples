```mermaid
erDiagram
    users ||--o{ mfa_factors : "(id) - (userId)"
    users ||--o{ mfa_recovery_codes : "(id) - (userId)"
    users ||--o{ memberships : "(id) - (userId)"
    projects ||--o{ memberships : "(id) - (projectId)"
    projects ||--o{ domains : "(id) - (projectId)"
    projects ||--o{ contacts : "(id) - (projectId)"
    projects ||--o{ templates : "(id) - (projectId)"
    projects ||--o{ segments : "(id) - (projectId)"
    contacts ||--o{ segment_memberships : "(id) - (contactId)"
    segments ||--o{ segment_memberships : "(id) - (segmentId)"
    segments |o--o{ campaigns : "(id) - (segmentId)"
    projects ||--o{ campaigns : "(id) - (projectId)"
    projects ||--o{ workflows : "(id) - (projectId)"
    workflows ||--o{ workflow_steps : "(id) - (workflowId)"
    templates |o--o{ workflow_steps : "(id) - (templateId)"
    workflow_steps ||--o{ workflow_transitions : "(id) - (fromStepId)"
    workflow_steps ||--o{ workflow_transitions : "(id) - (toStepId)"
    workflows ||--o{ workflow_executions : "(id) - (workflowId)"
    contacts ||--o{ workflow_executions : "(id) - (contactId)"
    workflow_steps |o--o{ workflow_executions : "(id) - (currentStepId)"
    workflow_executions ||--o{ workflow_step_executions : "(id) - (executionId)"
    workflow_steps ||--o{ workflow_step_executions : "(id) - (stepId)"
    contacts ||--o{ emails : "(id) - (contactId)"
    templates |o--o{ emails : "(id) - (templateId)"
    campaigns |o--o{ emails : "(id) - (campaignId)"
    workflow_executions |o--o{ emails : "(id) - (workflowExecutionId)"
    workflow_step_executions |o--o{ emails : "(id) - (workflowStepExecutionId)"
    projects ||--o{ emails : "(id) - (projectId)"
    projects ||--o{ events : "(id) - (projectId)"
    contacts |o--o{ events : "(id) - (contactId)"
    emails |o--o{ events : "(id) - (emailId)"
    projects ||--o{ idempotency_keys : "(id) - (projectId)"
    projects ||--o{ throttle_claims : "(id) - (projectId)"
    contacts |o--o{ throttle_claims : "(id) - (contactId)"
    workflows |o--o{ throttle_claims : "(id) - (workflowId)"
    projects ||--o{ api_keys : "(id) - (projectId)"
    users |o--o{ api_keys : "(id) - (createdById)"
    users |o--o{ api_keys : "(id) - (revokedById)"
    api_keys |o--o| api_keys : "(id) - (replacedById)"
    api_keys ||--o{ api_key_domains : "(id) - (apiKeyId)"
    domains ||--o{ api_key_domains : "(id) - (domainId)"
    users ||--o{ mcp_connections : "(id) - (userId)"
    mcp_connections ||--o{ mcp_connection_projects : "(id) - (connectionId)"
    projects ||--o{ mcp_connection_projects : "(id) - (projectId)"
    projects |o--o{ api_requests : "(id) - (projectId)"
    users {
        string id PK
        string email UK
        string password
        authmethod type
        boolean emailVerified
        datetime termsAcceptedAt
        string termsVersion
        datetime createdAt
        datetime updatedAt
    }
    mfa_factors {
        string id PK
        string userId FK
        mfafactortype type
        string secret
        int lastUsedStep
        string credentialId UK
        bytes publicKey
        bigint counter
        string[] transports
        string name
        datetime verifiedAt
        datetime lastUsedAt
        datetime createdAt
    }
    mfa_recovery_codes {
        string id PK
        string userId FK
        string codeHash UK
        datetime usedAt
        datetime createdAt
    }
    projects {
        string id PK
        string name
        string public UK
        boolean disabled
        projectdisabledreason disabledReason
        string customer UK
        string subscription UK
        cardverificationstatus cardVerification
        string cardVerificationIntent
        datetime cardVerificationAt
        string cardVerificationSession
        string cardVerificationPaymentMethod
        string cardVerificationFingerprint
        int cardVerificationAttempts
        int billingLimitWorkflows
        int billingLimitCampaigns
        int billingLimitTransactional
        int billingLimitInbound
        trackingmode tracking
        string language
        datetime createdAt
        datetime updatedAt
    }
    memberships {
        string userId PK, FK
        string projectId PK, FK
        role role
        datetime createdAt
        datetime updatedAt
    }
    domains {
        string id PK
        string domain UK
        boolean verified
        json dkimTokens
        string projectId FK, UK
        datetime createdAt
        datetime updatedAt
    }
    contacts {
        string id PK
        string email UK
        json data
        boolean subscribed
        datetime snoozedUntil "When set, `subscribed = false` is temporary rather than permanent: the snooze sweep resubscribes the contact once this passes. Suppression itself is still carried entirely by `subscribed`, so every send path filters snoozed contacts out without knowing this column exists.  Cleared by every other write to `subscribed` — including the bounce and complaint paths, so a suppressed address can never be woken back up."
        string projectId FK, UK
        datetime createdAt
        datetime updatedAt
    }
    templates {
        string id PK
        string name
        string description
        string subject
        string body
        string from
        string fromName
        string replyTo
        templatetype type
        boolean tracking
        string projectId FK
        datetime createdAt
        datetime updatedAt
    }
    segments {
        string id PK
        string name
        string description
        segmenttype type
        json condition
        boolean trackMembership
        int memberCount
        string projectId FK
        datetime createdAt
        datetime updatedAt
    }
    segment_memberships {
        string contactId PK, FK
        string segmentId PK, FK
        datetime enteredAt
        datetime exitedAt
        datetime createdAt
        datetime updatedAt
    }
    campaigns {
        string id PK
        string name
        string description
        campaignstatus status
        string subject
        string body
        string from
        string fromName
        string replyTo
        templatetype type
        boolean tracking
        campaignaudiencetype audienceType
        json audienceCondition
        string segmentId FK
        datetime scheduledFor
        string sentByApiKeyId "The API key that sent or scheduled the campaign; null when sent from the dashboard. No foreign key: key rows are never deleted. Campaign emails carry no key of their own."
        int totalRecipients
        int sentCount
        int deliveredCount
        int openedCount
        int clickedCount
        int bouncedCount
        int complainedCount
        int unsubscribedCount
        int untrackedCount
        boolean archived
        string projectId FK
        datetime sentAt
        datetime createdAt
        datetime updatedAt
    }
    workflows {
        string id PK
        string name
        string description
        boolean enabled
        workflowtriggertype triggerType
        json triggerConfig
        boolean allowReentry
        int throttleWindowSeconds
        string throttleKey
        string projectId FK
        datetime createdAt
        datetime updatedAt
    }
    workflow_steps {
        string id PK
        workflowsteptype type
        string name
        json position
        json config
        string workflowId FK
        string templateId FK
        datetime createdAt
        datetime updatedAt
    }
    workflow_transitions {
        string id PK
        string fromStepId FK
        string toStepId FK
        json condition
        int priority
        datetime createdAt
        datetime updatedAt
    }
    workflow_executions {
        string id PK
        string workflowId FK
        string contactId FK
        workflowexecutionstatus status
        string currentStepId FK
        string exitReason
        json context
        datetime startedAt
        datetime completedAt
        datetime createdAt
        datetime updatedAt
    }
    workflow_step_executions {
        string id PK
        string executionId FK
        string stepId FK
        stepexecutionstatus status
        datetime scheduledFor
        datetime executeAfter
        json output
        string error
        datetime startedAt
        datetime completedAt
        datetime createdAt
        datetime updatedAt
    }
    emails {
        string id PK
        string contactId FK
        string toName
        string subject
        string body
        string from
        string fromName
        string replyTo
        json headers
        json attachments
        string messageId UK
        emailsourcetype sourceType
        string templateId FK
        string campaignId FK
        string workflowExecutionId FK
        string workflowStepExecutionId FK
        boolean trackingOverride "The `tracking` field of the `POST /v1/send` call that created this email. Null leaves the decision to the template (or campaign), then the project's TrackingMode."
        boolean tracked "Whether this email went out with open and click tracking, stamped when SES accepts it, so later setting changes do not rewrite history. Null until it is sent, and for emails sent before this was recorded; reports count those as tracked."
        emailstatus status
        datetime scheduledFor "When a transactional email sent with `delivery.at` is due. Only meaningful while the status is SCHEDULED; the delayed queue job is the timer and the scheduled-email sweep re-queues any row still SCHEDULED past this time. The partial index on SCHEDULED rows is built by the background index builder, not a migration (see background-index-builder.ts)."
        datetime sentAt
        datetime deliveredAt
        datetime openedAt
        datetime clickedAt
        datetime bouncedAt
        datetime complainedAt
        datetime unsubscribedAt "When the recipient opted out from this email (unsubscribe or snooze). Only set for opt-outs attributed to a campaign email and counted in `Campaign.unsubscribedCount`, in the same transaction, so the stamped rows are the list behind that figure. Indexed by a partial index built in the background (see background-index-builder.ts)."
        int opens
        int clicks
        boolean simulated "The address handed to SES belonged to the mailbox simulator (`@simulator.amazonses.com`), stamped at send time from the address actually used -- which is the recipient override when one is set, not necessarily `contact.email`.  AWS itself excludes simulator mail from bounce rates, complaint rates, sending quotas and reputation metrics, so Plunk's security rates exclude it from both the numerator and the denominator. The events themselves are untouched: the webhook fires, the activity feed shows the bounce, the contact is still suppressed."
        string error
        string apiKeyId "The API key behind a transactional send (`/v1/send` or SMTP). No foreign key: key rows are never deleted. Not indexed yet."
        string projectId FK
        datetime createdAt
        datetime updatedAt
    }
    events {
        string id PK
        string name
        json data
        string projectId FK
        string contactId FK
        string emailId FK
        datetime createdAt
    }
    idempotency_keys {
        string id PK
        string key UK
        string projectId FK, UK
        string method
        string path
        int statusCode
        datetime createdAt
        datetime expiresAt
    }
    throttle_claims {
        string id PK
        string projectId FK, UK
        string key UK
        string recipientKey UK
        string contactId FK
        string emailId
        string workflowId FK
        int windowSeconds
        datetime expiresAt
        datetime createdAt
        datetime updatedAt
    }
    api_keys {
        string id PK
        string projectId FK
        string name
        string hash UK
        string lastFour
        apikeyformat format
        boolean fullAccess "fullAccess ignores `permissions` and includes future resources. Otherwise `permissions` maps resource -> #quot;read#quot; | #quot;write#quot;; a missing resource means no access."
        json permissions
        boolean domainRestricted "A separate flag so deleting the last allowed domain blocks the key instead of opening it up"
        datetime expiresAt
        datetime expiryWarnedAt
        datetime createdAt
        string createdById FK
        string createdByEmail
        datetime lastUsedAt
        datetime revokedAt
        string revokedById FK
        string revokedByEmail
        string revokeReason
        string replacedById FK, UK "Set on the old key when it is rolled"
        datetime updatedAt
    }
    api_key_domains {
        string apiKeyId PK, FK
        string domainId PK, FK
    }
    oauth_records {
        string id PK
        string model
        json payload
        string grantId
        datetime expiresAt
        datetime consumedAt
        datetime createdAt
    }
    mcp_connections {
        string id PK
        string grantId UK
        string userId FK
        string clientId
        string clientName
        boolean allProjects "allProjects includes projects the user joins or creates later. Otherwise only `projects`."
        boolean readOnly
        boolean canCreateProjects
        datetime createdAt
        datetime lastUsedAt
        datetime revokedAt
    }
    mcp_connection_projects {
        string connectionId PK, FK
        string projectId PK, FK
    }
    api_requests {
        string id PK
        string method
        string path
        int statusCode
        int duration
        string projectId FK
        string userId
        string authType
        string apiKeyId "Secret key that made the request. No foreign key: key rows are never deleted. Its index (apiKeyId, createdAt DESC) is built by the background index builder."
        string mcpConnectionId "AI app connection that made the request. No foreign key, like apiKeyId."
        string ip
        string userAgent
        string errorCode
        string errorMessage
        int requestSize
        int responseSize
        datetime createdAt
    }
```