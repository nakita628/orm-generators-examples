import type { ColumnType } from 'kysely'

export type Generated<T> =
  T extends ColumnType<infer S, infer I, infer U>
    ? ColumnType<S, I | undefined, U>
    : ColumnType<T, T | undefined, T>

export type Timestamp = ColumnType<Date, Date | string, Date | string>

export type ProjectDisabledReason =
  | 'PAYMENT_FAILED'
  | 'EMAIL_REPUTATION'
  | 'PHISHING_DETECTED'
  | 'COLD_OUTREACH'
  | 'CARD_VERIFICATION_FAILED'
  | 'CARD_VERIFICATION_REQUIRED'
  | 'MANUAL'

export type CardVerificationStatus = 'PENDING' | 'VERIFIED' | 'REQUIRES_ACTION' | 'FAILED'

export type ApiKeyFormat = 'LEGACY' | 'V1'

export type MfaFactorType = 'TOTP' | 'PASSKEY'

export type AuthMethod = 'PASSWORD' | 'GOOGLE_OAUTH' | 'GITHUB_OAUTH' | 'AUTHENTIK_OAUTH'

export type Role = 'OWNER' | 'ADMIN' | 'MEMBER'

export type TemplateType = 'TRANSACTIONAL' | 'MARKETING' | 'HEADLESS'

export type TrackingMode = 'ENABLED' | 'DISABLED' | 'MARKETING_ONLY'

export type CampaignStatus = 'DRAFT' | 'SCHEDULED' | 'SENDING' | 'SENT' | 'CANCELLED'

export type CampaignAudienceType = 'ALL' | 'FILTERED' | 'SEGMENT'

export type WorkflowTriggerType = 'EVENT' | 'MANUAL' | 'SCHEDULE'

export type WorkflowStepType =
  | 'TRIGGER'
  | 'SEND_EMAIL'
  | 'DELAY'
  | 'WAIT_FOR_EVENT'
  | 'CONDITION'
  | 'EXIT'
  | 'WEBHOOK'
  | 'UPDATE_CONTACT'

export type WorkflowExecutionStatus =
  | 'RUNNING'
  | 'WAITING'
  | 'COMPLETED'
  | 'EXITED'
  | 'FAILED'
  | 'CANCELLED'

export type StepExecutionStatus =
  | 'PENDING'
  | 'SCHEDULED'
  | 'WAITING'
  | 'RUNNING'
  | 'COMPLETED'
  | 'SKIPPED'
  | 'FAILED'

export type SegmentType = 'DYNAMIC' | 'STATIC'

export type EmailSourceType = 'TRANSACTIONAL' | 'CAMPAIGN' | 'WORKFLOW' | 'INBOUND'

export type EmailStatus =
  | 'SCHEDULED'
  | 'CANCELLED'
  | 'PENDING'
  | 'SENDING'
  | 'SENT'
  | 'DELIVERED'
  | 'RECEIVED'
  | 'OPENED'
  | 'CLICKED'
  | 'BOUNCED'
  | 'COMPLAINED'
  | 'FAILED'

export interface User {
  id: string
  email: string
  password: string | null
  type: AuthMethod
  emailVerified: Generated<boolean>
  termsAcceptedAt: Timestamp | null
  termsVersion: string | null
  createdAt: Generated<Timestamp>
  updatedAt: Timestamp
}

/**
 * A second factor a user signs in with. Kept off the User row because UserService caches whole
 * users in Redis, and secrets must not be copied there. One row per factor: at most one
 * authenticator app, and any number of passkeys.
 */
export interface MfaFactor {
  id: string
  userId: string
  type: MfaFactorType
  secret: string | null
  lastUsedStep: number | null
  credentialId: string | null
  publicKey: Buffer | null
  counter: ColumnType<string, bigint | number | string, bigint | number | string> | null
  transports: string[]
  name: string | null
  verifiedAt: Timestamp | null
  lastUsedAt: Timestamp | null
  createdAt: Generated<Timestamp>
}

/**
 * Single-use codes for signing in without the second factor. Stored as an HMAC keyed with
 * TWO_FACTOR_ENCRYPTION_KEY: the codes are random and high-entropy, so a fast keyed hash is safe
 * and lets a submitted code be found with one indexed lookup.
 */
export interface MfaRecoveryCode {
  id: string
  userId: string
  codeHash: string
  usedAt: Timestamp | null
  createdAt: Generated<Timestamp>
}

export interface Project {
  id: string
  name: string
  public: string
  disabled: Generated<boolean>
  disabledReason: ProjectDisabledReason | null
  customer: string | null
  subscription: string | null
  cardVerification: CardVerificationStatus | null
  cardVerificationIntent: string | null
  cardVerificationAt: Timestamp | null
  cardVerificationSession: string | null
  cardVerificationPaymentMethod: string | null
  cardVerificationFingerprint: string | null
  cardVerificationAttempts: Generated<number>
  billingLimitWorkflows: number | null
  billingLimitCampaigns: number | null
  billingLimitTransactional: number | null
  billingLimitInbound: number | null
  tracking: Generated<TrackingMode>
  language: Generated<string>
  createdAt: Generated<Timestamp>
  updatedAt: Timestamp
}

export interface Membership {
  userId: string
  projectId: string
  role: Generated<Role>
  createdAt: Generated<Timestamp>
  updatedAt: Timestamp
}

export interface Domain {
  id: string
  domain: string
  verified: Generated<boolean>
  dkimTokens: unknown
  projectId: string
  createdAt: Generated<Timestamp>
  updatedAt: Timestamp
}

export interface Contact {
  id: string
  email: string
  data: unknown
  subscribed: Generated<boolean>
  /**
   * When set, `subscribed = false` is temporary rather than permanent: the snooze
   * sweep resubscribes the contact once this passes. Suppression itself is still
   * carried entirely by `subscribed`, so every send path filters snoozed contacts
   * out without knowing this column exists.
   *
   * Cleared by every other write to `subscribed` — including the bounce and
   * complaint paths, so a suppressed address can never be woken back up.
   */
  snoozedUntil: Timestamp | null
  projectId: string
  createdAt: Generated<Timestamp>
  updatedAt: Timestamp
}

export interface Template {
  id: string
  name: string
  description: string | null
  subject: string
  body: string
  from: string
  fromName: string | null
  replyTo: string | null
  type: Generated<TemplateType>
  tracking: boolean | null
  projectId: string
  createdAt: Generated<Timestamp>
  updatedAt: Timestamp
}

export interface Segment {
  id: string
  name: string
  description: string | null
  type: Generated<SegmentType>
  condition: unknown
  trackMembership: Generated<boolean>
  memberCount: Generated<number>
  projectId: string
  createdAt: Generated<Timestamp>
  updatedAt: Timestamp
}

export interface SegmentMembership {
  contactId: string
  segmentId: string
  enteredAt: Generated<Timestamp>
  exitedAt: Timestamp | null
  createdAt: Generated<Timestamp>
  updatedAt: Timestamp
}

export interface Campaign {
  id: string
  name: string
  description: string | null
  status: Generated<CampaignStatus>
  subject: string
  body: string
  from: string
  fromName: string | null
  replyTo: string | null
  type: Generated<TemplateType>
  tracking: boolean | null
  audienceType: Generated<CampaignAudienceType>
  audienceCondition: unknown
  segmentId: string | null
  scheduledFor: Timestamp | null
  /**
   * The API key that sent or scheduled the campaign; null when sent from the dashboard. No foreign
   * key: key rows are never deleted. Campaign emails carry no key of their own.
   */
  sentByApiKeyId: string | null
  totalRecipients: Generated<number>
  sentCount: Generated<number>
  deliveredCount: Generated<number>
  openedCount: Generated<number>
  clickedCount: Generated<number>
  bouncedCount: Generated<number>
  complainedCount: Generated<number>
  unsubscribedCount: Generated<number>
  untrackedCount: Generated<number>
  archived: Generated<boolean>
  projectId: string
  sentAt: Timestamp | null
  createdAt: Generated<Timestamp>
  updatedAt: Timestamp
}

export interface Workflow {
  id: string
  name: string
  description: string | null
  enabled: Generated<boolean>
  triggerType: WorkflowTriggerType
  triggerConfig: unknown
  allowReentry: Generated<boolean>
  throttleWindowSeconds: number | null
  throttleKey: string | null
  projectId: string
  createdAt: Generated<Timestamp>
  updatedAt: Timestamp
}

export interface WorkflowStep {
  id: string
  type: WorkflowStepType
  name: string
  position: unknown
  config: unknown
  workflowId: string
  templateId: string | null
  createdAt: Generated<Timestamp>
  updatedAt: Timestamp
}

export interface WorkflowTransition {
  id: string
  fromStepId: string
  toStepId: string
  condition: unknown
  priority: Generated<number>
  createdAt: Generated<Timestamp>
  updatedAt: Timestamp
}

export interface WorkflowExecution {
  id: string
  workflowId: string
  contactId: string
  status: Generated<WorkflowExecutionStatus>
  currentStepId: string | null
  exitReason: string | null
  context: unknown
  startedAt: Generated<Timestamp>
  completedAt: Timestamp | null
  createdAt: Generated<Timestamp>
  updatedAt: Timestamp
}

export interface WorkflowStepExecution {
  id: string
  executionId: string
  stepId: string
  status: Generated<StepExecutionStatus>
  scheduledFor: Timestamp | null
  executeAfter: Timestamp | null
  output: unknown
  error: string | null
  startedAt: Timestamp | null
  completedAt: Timestamp | null
  createdAt: Generated<Timestamp>
  updatedAt: Timestamp
}

export interface Email {
  id: string
  contactId: string
  toName: string | null
  subject: string
  body: string
  from: string
  fromName: string | null
  replyTo: string | null
  headers: unknown
  attachments: unknown
  messageId: string | null
  sourceType: EmailSourceType
  templateId: string | null
  campaignId: string | null
  workflowExecutionId: string | null
  workflowStepExecutionId: string | null
  /**
   * The `tracking` field of the `POST /v1/send` call that created this email. Null leaves the
   * decision to the template (or campaign), then the project's TrackingMode.
   */
  trackingOverride: boolean | null
  /**
   * Whether this email went out with open and click tracking, stamped when SES accepts it, so
   * later setting changes do not rewrite history. Null until it is sent, and for emails sent
   * before this was recorded; reports count those as tracked.
   */
  tracked: boolean | null
  status: Generated<EmailStatus>
  /**
   * When a transactional email sent with `delivery.at` is due. Only meaningful while the
   * status is SCHEDULED; the delayed queue job is the timer and the scheduled-email sweep
   * re-queues any row still SCHEDULED past this time. The partial index on SCHEDULED rows
   * is built by the background index builder, not a migration (see background-index-builder.ts).
   */
  scheduledFor: Timestamp | null
  sentAt: Timestamp | null
  deliveredAt: Timestamp | null
  openedAt: Timestamp | null
  clickedAt: Timestamp | null
  bouncedAt: Timestamp | null
  complainedAt: Timestamp | null
  /**
   * When the recipient opted out from this email (unsubscribe or snooze). Only set for
   * opt-outs attributed to a campaign email and counted in `Campaign.unsubscribedCount`,
   * in the same transaction, so the stamped rows are the list behind that figure. Indexed
   * by a partial index built in the background (see background-index-builder.ts).
   */
  unsubscribedAt: Timestamp | null
  opens: Generated<number>
  clicks: Generated<number>
  /**
   * The address handed to SES belonged to the mailbox simulator
   * (`@simulator.amazonses.com`), stamped at send time from the address actually used --
   * which is the recipient override when one is set, not necessarily `contact.email`.
   *
   * AWS itself excludes simulator mail from bounce rates, complaint rates, sending quotas
   * and reputation metrics, so Plunk's security rates exclude it from both the numerator
   * and the denominator. The events themselves are untouched: the webhook fires, the
   * activity feed shows the bounce, the contact is still suppressed.
   */
  simulated: Generated<boolean>
  error: string | null
  /**
   * The API key behind a transactional send (`/v1/send` or SMTP). No foreign key: key rows are
   * never deleted. Not indexed yet.
   */
  apiKeyId: string | null
  projectId: string
  createdAt: Generated<Timestamp>
  updatedAt: Timestamp
}

export interface Event {
  id: string
  name: string
  data: unknown
  projectId: string
  contactId: string | null
  emailId: string | null
  createdAt: Generated<Timestamp>
}

export interface IdempotencyKey {
  id: string
  key: string
  projectId: string
  method: string
  path: string
  statusCode: number | null
  createdAt: Generated<Timestamp>
  expiresAt: Timestamp
}

/**
 * One transactional notification held for one recipient (or for the whole project) by a
 * send with `delivery.throttle`. While it is held, the same notification is not sent again.
 *
 * The claim is taken by inserting (or taking over an expired) row, so the unique constraint
 * decides the race between concurrent sends, like `IdempotencyKey`. It is held from the
 * moment the send is accepted, re-anchored to the real send time once SES has the message,
 * and released when the email never gets there (cancelled, or failed before sending).
 */
export interface ThrottleClaim {
  id: string
  projectId: string
  key: string
  recipientKey: string
  contactId: string | null
  emailId: string | null
  workflowId: string | null
  windowSeconds: number | null
  expiresAt: Timestamp | null
  createdAt: Generated<Timestamp>
  updatedAt: Timestamp
}

/**
 * A secret API key. Only the sha256 of the key is stored; the key itself is shown once. Rows are
 * never deleted: revoked keys keep who revoked them and why, and requests and emails point here.
 */
export interface ApiKey {
  id: string
  projectId: string
  name: string
  hash: string
  lastFour: string
  format: ApiKeyFormat
  /**
   * fullAccess ignores `permissions` and includes future resources. Otherwise `permissions` maps
   * resource -> "read" | "write"; a missing resource means no access.
   */
  fullAccess: Generated<boolean>
  permissions: Generated<unknown>
  /** A separate flag so deleting the last allowed domain blocks the key instead of opening it up */
  domainRestricted: Generated<boolean>
  expiresAt: Timestamp | null
  expiryWarnedAt: Timestamp | null
  createdAt: Generated<Timestamp>
  createdById: string | null
  createdByEmail: string | null
  lastUsedAt: Timestamp | null
  revokedAt: Timestamp | null
  revokedById: string | null
  revokedByEmail: string | null
  revokeReason: string | null
  /** Set on the old key when it is rolled */
  replacedById: string | null
  updatedAt: Timestamp
}

export interface ApiKeyDomain {
  apiKeyId: string
  domainId: string
}

/**
 * What the OAuth server behind the hosted MCP endpoint stores: clients, grants, codes and tokens.
 * `id` is "<model>:<sha256 of the token or id>", so a copy of this table contains no usable token.
 */
export interface OauthRecord {
  id: string
  model: string
  payload: unknown
  grantId: string | null
  expiresAt: Timestamp | null
  consumedAt: Timestamp | null
  createdAt: Generated<Timestamp>
}

/**
 * An AI app a user signed in to Plunk from, and what they allowed it to do. Their own role in each
 * project still applies on top, and is checked on every request.
 */
export interface McpConnection {
  id: string
  grantId: string
  userId: string
  clientId: string
  clientName: string
  /** allProjects includes projects the user joins or creates later. Otherwise only `projects`. */
  allProjects: Generated<boolean>
  readOnly: Generated<boolean>
  canCreateProjects: Generated<boolean>
  createdAt: Generated<Timestamp>
  lastUsedAt: Timestamp | null
  revokedAt: Timestamp | null
}

export interface McpConnectionProject {
  connectionId: string
  projectId: string
}

export interface ApiRequest {
  id: string
  method: string
  path: string
  statusCode: number
  duration: number
  projectId: string | null
  userId: string | null
  authType: string | null
  /**
   * Secret key that made the request. No foreign key: key rows are never deleted. Its index
   * (apiKeyId, createdAt DESC) is built by the background index builder.
   */
  apiKeyId: string | null
  /** AI app connection that made the request. No foreign key, like apiKeyId. */
  mcpConnectionId: string | null
  ip: string | null
  userAgent: string | null
  errorCode: string | null
  errorMessage: string | null
  requestSize: number | null
  responseSize: number | null
  createdAt: Generated<Timestamp>
}

export interface DB {
  users: User
  mfa_factors: MfaFactor
  mfa_recovery_codes: MfaRecoveryCode
  projects: Project
  memberships: Membership
  domains: Domain
  contacts: Contact
  templates: Template
  segments: Segment
  segment_memberships: SegmentMembership
  campaigns: Campaign
  workflows: Workflow
  workflow_steps: WorkflowStep
  workflow_transitions: WorkflowTransition
  workflow_executions: WorkflowExecution
  workflow_step_executions: WorkflowStepExecution
  emails: Email
  events: Event
  idempotency_keys: IdempotencyKey
  throttle_claims: ThrottleClaim
  api_keys: ApiKey
  api_key_domains: ApiKeyDomain
  oauth_records: OauthRecord
  mcp_connections: McpConnection
  mcp_connection_projects: McpConnectionProject
  api_requests: ApiRequest
}
