import uuid
from datetime import datetime
from datetime import timezone as dt_timezone
from typing import Any, TypeVar

from django.conf import settings
from django.contrib.postgres.fields import ArrayField
from django.contrib.postgres.indexes import GinIndex
from django.db import models
from django.db.backends.base.base import BaseDatabaseWrapper
from django.db.models.expressions import RawSQL
from django.utils import timezone


class _UtcInstant(models.Func):
    template = "%(expressions)s"
    output_field = models.DateTimeField()

    def as_postgresql(self, compiler: Any, connection: BaseDatabaseWrapper, **extra_context: Any) -> Any:
        return self.as_sql(compiler, connection, template="(%(expressions)s AT TIME ZONE 'UTC')", **extra_context)


class UtcDateTimeField(models.DateTimeField):  # type: ignore[type-arg]
    def __init__(self, *args: Any, db_column_type: str | None = None, **kwargs: Any) -> None:
        self.db_column_type = db_column_type
        super().__init__(*args, **kwargs)

    def deconstruct(self) -> Any:
        name, path, args, kwargs = super().deconstruct()
        if self.db_column_type is not None:
            kwargs["db_column_type"] = self.db_column_type
        return name, path, args, kwargs

    def db_type(self, connection: BaseDatabaseWrapper) -> str | None:
        if self.db_column_type is not None and connection.vendor == "postgresql":
            return self.db_column_type
        return super().db_type(connection)

    def get_db_prep_value(self, value: Any, connection: BaseDatabaseWrapper, prepared: bool = False) -> Any:
        if not prepared:
            value = self.get_prep_value(value)
        if not isinstance(value, datetime):
            return super().get_db_prep_value(value, connection, prepared=True)
        if timezone.is_naive(value):
            value = timezone.make_aware(value, timezone.get_default_timezone())
        value = value.astimezone(dt_timezone.utc)
        if connection.vendor == "sqlite":
            return value.isoformat(timespec="milliseconds")
        return connection.ops.adapt_datetimefield_value(value.replace(tzinfo=None))

    def from_db_value(self, value: datetime | None, expression: Any, connection: BaseDatabaseWrapper) -> datetime | None:
        if value is None:
            return None
        if timezone.is_naive(value):
            value = value.replace(tzinfo=dt_timezone.utc)
        return value if settings.USE_TZ else timezone.make_naive(value, timezone.get_default_timezone())

    def get_transform(self, lookup_name: str) -> Any:
        transform = super().get_transform(lookup_name)
        return None if transform is None else lambda lhs: transform(_UtcInstant(lhs))


class UtcAutoNowDateTimeField(UtcDateTimeField):
    def stamp(self) -> datetime:
        return now_milliseconds()

    def pre_save(self, model_instance: models.Model, add: bool) -> Any:
        if not self.auto_now:
            return super().pre_save(model_instance, add)
        value = self.stamp()
        setattr(model_instance, self.attname, value)
        return value


_M = TypeVar("_M", bound=models.Model)


class AutoNowQuerySet(models.QuerySet[_M]):
    def update(self, **kwargs: Any) -> int:
        for field in self.model._meta.concrete_fields:
            if getattr(field, "auto_now", False):
                kwargs.setdefault(field.name, getattr(field, "stamp", timezone.now)())
        return super().update(**kwargs)


def uuid4_str() -> str:
    return str(uuid.uuid4())


def now_milliseconds() -> datetime:
    now = timezone.now()
    return now.replace(microsecond=now.microsecond // 1000 * 1000)


class ProjectDisabledReason(models.TextChoices):
    PAYMENT_FAILED = "PAYMENT_FAILED"
    EMAIL_REPUTATION = "EMAIL_REPUTATION"
    PHISHING_DETECTED = "PHISHING_DETECTED"
    COLD_OUTREACH = "COLD_OUTREACH"
    CARD_VERIFICATION_FAILED = "CARD_VERIFICATION_FAILED"
    CARD_VERIFICATION_REQUIRED = "CARD_VERIFICATION_REQUIRED"
    MANUAL = "MANUAL"


class CardVerificationStatus(models.TextChoices):
    PENDING = "PENDING"
    VERIFIED = "VERIFIED"
    REQUIRES_ACTION = "REQUIRES_ACTION"
    FAILED = "FAILED"


class ApiKeyFormat(models.TextChoices):
    LEGACY = "LEGACY"
    V1 = "V1"


class MfaFactorType(models.TextChoices):
    TOTP = "TOTP"
    PASSKEY = "PASSKEY"


class AuthMethod(models.TextChoices):
    PASSWORD = "PASSWORD"
    GOOGLE_OAUTH = "GOOGLE_OAUTH"
    GITHUB_OAUTH = "GITHUB_OAUTH"
    AUTHENTIK_OAUTH = "AUTHENTIK_OAUTH"


class Role(models.TextChoices):
    OWNER = "OWNER"
    ADMIN = "ADMIN"
    MEMBER = "MEMBER"


class TemplateType(models.TextChoices):
    TRANSACTIONAL = "TRANSACTIONAL"
    MARKETING = "MARKETING"
    HEADLESS = "HEADLESS"


class TrackingMode(models.TextChoices):
    ENABLED = "ENABLED"
    DISABLED = "DISABLED"
    MARKETING_ONLY = "MARKETING_ONLY"


class CampaignStatus(models.TextChoices):
    DRAFT = "DRAFT"
    SCHEDULED = "SCHEDULED"
    SENDING = "SENDING"
    SENT = "SENT"
    CANCELLED = "CANCELLED"


class CampaignAudienceType(models.TextChoices):
    ALL = "ALL"
    FILTERED = "FILTERED"
    SEGMENT = "SEGMENT"


class WorkflowTriggerType(models.TextChoices):
    EVENT = "EVENT"
    MANUAL = "MANUAL"
    SCHEDULE = "SCHEDULE"


class WorkflowStepType(models.TextChoices):
    TRIGGER = "TRIGGER"
    SEND_EMAIL = "SEND_EMAIL"
    DELAY = "DELAY"
    WAIT_FOR_EVENT = "WAIT_FOR_EVENT"
    CONDITION = "CONDITION"
    EXIT = "EXIT"
    WEBHOOK = "WEBHOOK"
    UPDATE_CONTACT = "UPDATE_CONTACT"


class WorkflowExecutionStatus(models.TextChoices):
    RUNNING = "RUNNING"
    WAITING = "WAITING"
    COMPLETED = "COMPLETED"
    EXITED = "EXITED"
    FAILED = "FAILED"
    CANCELLED = "CANCELLED"


class StepExecutionStatus(models.TextChoices):
    PENDING = "PENDING"
    SCHEDULED = "SCHEDULED"
    WAITING = "WAITING"
    RUNNING = "RUNNING"
    COMPLETED = "COMPLETED"
    SKIPPED = "SKIPPED"
    FAILED = "FAILED"


class SegmentType(models.TextChoices):
    DYNAMIC = "DYNAMIC"
    STATIC = "STATIC"


class EmailSourceType(models.TextChoices):
    TRANSACTIONAL = "TRANSACTIONAL"
    CAMPAIGN = "CAMPAIGN"
    WORKFLOW = "WORKFLOW"
    INBOUND = "INBOUND"


class EmailStatus(models.TextChoices):
    SCHEDULED = "SCHEDULED"
    CANCELLED = "CANCELLED"
    PENDING = "PENDING"
    SENDING = "SENDING"
    SENT = "SENT"
    DELIVERED = "DELIVERED"
    RECEIVED = "RECEIVED"
    OPENED = "OPENED"
    CLICKED = "CLICKED"
    BOUNCED = "BOUNCED"
    COMPLAINED = "COMPLAINED"
    FAILED = "FAILED"


class User(models.Model):
    id = models.TextField(primary_key=True, default=uuid4_str)
    email = models.TextField(unique=True)
    password = models.TextField(null=True)
    type = models.TextField(choices=AuthMethod.choices)
    email_verified = models.BooleanField(db_column="emailVerified", default=False, db_default=False)
    terms_accepted_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="termsAcceptedAt")
    terms_version = models.TextField(null=True, db_column="termsVersion")
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "users"


class MfaFactor(models.Model):
    """A second factor a user signs in with. Kept off the User row because UserService caches whole
    users in Redis, and secrets must not be copied there. One row per factor: at most one
    authenticator app, and any number of passkeys.
    """

    id = models.TextField(primary_key=True, default=uuid4_str)
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="mfa_factors", db_column="userId", db_index=False)
    type = models.TextField(choices=MfaFactorType.choices)
    secret = models.TextField(null=True)
    last_used_step = models.IntegerField(null=True, db_column="lastUsedStep")
    credential_id = models.TextField(null=True, unique=True, db_column="credentialId")
    public_key = models.BinaryField(null=True, db_column="publicKey")
    counter = models.BigIntegerField(null=True)
    transports = ArrayField(models.TextField())
    name = models.TextField(null=True)
    verified_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="verifiedAt")
    last_used_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="lastUsedAt")
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))

    class Meta:
        db_table = "mfa_factors"
        indexes = [
            models.Index(fields=["user"]),
        ]


class MfaRecoveryCode(models.Model):
    """Single-use codes for signing in without the second factor. Stored as an HMAC keyed with
    TWO_FACTOR_ENCRYPTION_KEY: the codes are random and high-entropy, so a fast keyed hash is safe
    and lets a submitted code be found with one indexed lookup.
    """

    id = models.TextField(primary_key=True, default=uuid4_str)
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="mfa_recovery_codes", db_column="userId", db_index=False)
    code_hash = models.TextField(unique=True, db_column="codeHash")
    used_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="usedAt")
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))

    class Meta:
        db_table = "mfa_recovery_codes"
        indexes = [
            models.Index(fields=["user"]),
        ]


class Project(models.Model):
    id = models.TextField(primary_key=True, default=uuid4_str)
    name = models.TextField()
    public = models.TextField(unique=True)
    disabled = models.BooleanField(default=False, db_default=False)
    disabled_reason = models.TextField(choices=ProjectDisabledReason.choices, null=True, db_column="disabledReason")
    customer = models.TextField(null=True, unique=True)
    subscription = models.TextField(null=True, unique=True)
    card_verification = models.TextField(choices=CardVerificationStatus.choices, null=True, db_column="cardVerification")
    card_verification_intent = models.TextField(null=True, db_column="cardVerificationIntent")
    card_verification_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="cardVerificationAt")
    card_verification_session = models.TextField(null=True, db_column="cardVerificationSession")
    card_verification_payment_method = models.TextField(null=True, db_column="cardVerificationPaymentMethod")
    card_verification_fingerprint = models.TextField(null=True, db_column="cardVerificationFingerprint")
    card_verification_attempts = models.IntegerField(db_column="cardVerificationAttempts", default=0, db_default=0)
    billing_limit_workflows = models.IntegerField(null=True, db_column="billingLimitWorkflows")
    billing_limit_campaigns = models.IntegerField(null=True, db_column="billingLimitCampaigns")
    billing_limit_transactional = models.IntegerField(null=True, db_column="billingLimitTransactional")
    billing_limit_inbound = models.IntegerField(null=True, db_column="billingLimitInbound")
    tracking = models.TextField(choices=TrackingMode.choices, default=TrackingMode.ENABLED, db_default=TrackingMode.ENABLED)
    language = models.TextField(default="en", db_default="en")
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "projects"
        indexes = [
            models.Index(fields=["card_verification", "card_verification_at"]),
        ]


class Membership(models.Model):
    pk = models.CompositePrimaryKey("user_id", "project_id")
    user = models.ForeignKey("User", on_delete=models.RESTRICT, related_name="memberships", db_column="userId", db_index=False)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="members", db_column="projectId", db_index=False)
    role = models.TextField(choices=Role.choices, default=Role.MEMBER, db_default=Role.MEMBER)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "memberships"


class Domain(models.Model):
    id = models.TextField(primary_key=True, default=uuid4_str)
    domain = models.TextField()
    verified = models.BooleanField(default=False, db_default=False)
    dkim_tokens = models.JSONField(null=True, db_column="dkimTokens")
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="domains", db_column="projectId", db_index=False)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "domains"
        constraints = [
            models.UniqueConstraint(fields=["project", "domain"], name="domains_projectId_domain_key"),
        ]
        indexes = [
            models.Index(fields=["project"]),
            models.Index(fields=["project", "verified"]),
        ]


class Contact(models.Model):
    id = models.TextField(primary_key=True, default=uuid4_str)
    email = models.TextField()
    data = models.JSONField(null=True)
    subscribed = models.BooleanField(default=True, db_default=True)
    snoozed_until = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="snoozedUntil")
    """When set, `subscribed = false` is temporary rather than permanent: the snooze
    sweep resubscribes the contact once this passes. Suppression itself is still
    carried entirely by `subscribed`, so every send path filters snoozed contacts
    out without knowing this column exists.

    Cleared by every other write to `subscribed` — including the bounce and
    complaint paths, so a suppressed address can never be woken back up.
    """
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="contacts", db_column="projectId", db_index=False)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "contacts"
        constraints = [
            models.UniqueConstraint(fields=["project", "email"], name="contacts_projectId_email_key"),
        ]
        indexes = [
            models.Index(fields=["project"]),
            models.Index(fields=["project", "subscribed"]),
            models.Index(fields=["snoozed_until"]),
            GinIndex(fields=["data"], name="contacts_data_idx", opclasses=["jsonb_ops"]),
        ]


class Template(models.Model):
    id = models.TextField(primary_key=True, default=uuid4_str)
    name = models.TextField()
    description = models.TextField(null=True)
    subject = models.TextField()
    body = models.TextField()
    from_field = models.TextField(db_column="from")
    from_name = models.TextField(null=True, db_column="fromName")
    reply_to = models.TextField(null=True, db_column="replyTo")
    type = models.TextField(choices=TemplateType.choices, default=TemplateType.MARKETING, db_default=TemplateType.MARKETING)
    tracking = models.BooleanField(null=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="templates", db_column="projectId", db_index=False)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "templates"
        indexes = [
            models.Index(fields=["project"]),
            models.Index(fields=["project", "type"]),
        ]


class Segment(models.Model):
    id = models.TextField(primary_key=True, default=uuid4_str)
    name = models.TextField()
    description = models.TextField(null=True)
    type = models.TextField(choices=SegmentType.choices, default=SegmentType.DYNAMIC, db_default=SegmentType.DYNAMIC)
    condition = models.JSONField(null=True)
    track_membership = models.BooleanField(db_column="trackMembership", default=False, db_default=False)
    member_count = models.IntegerField(db_column="memberCount", default=0, db_default=0)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="segments", db_column="projectId", db_index=False)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "segments"
        indexes = [
            models.Index(fields=["project"]),
            GinIndex(fields=["condition"], name="segments_condition_idx", opclasses=["jsonb_ops"]),
        ]


class SegmentMembership(models.Model):
    pk = models.CompositePrimaryKey("contact_id", "segment_id")
    contact = models.ForeignKey("Contact", on_delete=models.CASCADE, related_name="segment_memberships", db_column="contactId", db_index=False)
    segment = models.ForeignKey("Segment", on_delete=models.CASCADE, related_name="memberships", db_column="segmentId", db_index=False)
    entered_at = UtcDateTimeField(db_column_type="timestamp(3)", db_column="enteredAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    exited_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="exitedAt")
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "segment_memberships"
        indexes = [
            models.Index(fields=["segment", "exited_at"]),
            models.Index(fields=["contact", "exited_at"]),
            models.Index(fields=["entered_at"]),
        ]


class Campaign(models.Model):
    id = models.TextField(primary_key=True, default=uuid4_str)
    name = models.TextField()
    description = models.TextField(null=True)
    status = models.TextField(choices=CampaignStatus.choices, default=CampaignStatus.DRAFT, db_default=CampaignStatus.DRAFT)
    subject = models.TextField()
    body = models.TextField()
    from_field = models.TextField(db_column="from")
    from_name = models.TextField(null=True, db_column="fromName")
    reply_to = models.TextField(null=True, db_column="replyTo")
    type = models.TextField(choices=TemplateType.choices, default=TemplateType.MARKETING, db_default=TemplateType.MARKETING)
    tracking = models.BooleanField(null=True)
    audience_type = models.TextField(choices=CampaignAudienceType.choices, db_column="audienceType", default=CampaignAudienceType.ALL, db_default=CampaignAudienceType.ALL)
    audience_condition = models.JSONField(null=True, db_column="audienceCondition")
    segment = models.ForeignKey("Segment", on_delete=models.SET_NULL, related_name="campaigns", db_column="segmentId", null=True, db_index=False)
    scheduled_for = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="scheduledFor")
    sent_by_api_key_id = models.TextField(null=True, db_column="sentByApiKeyId")
    """The API key that sent or scheduled the campaign; null when sent from the dashboard. No foreign
    key: key rows are never deleted. Campaign emails carry no key of their own.
    """
    total_recipients = models.IntegerField(db_column="totalRecipients", default=0, db_default=0)
    sent_count = models.IntegerField(db_column="sentCount", default=0, db_default=0)
    delivered_count = models.IntegerField(db_column="deliveredCount", default=0, db_default=0)
    opened_count = models.IntegerField(db_column="openedCount", default=0, db_default=0)
    clicked_count = models.IntegerField(db_column="clickedCount", default=0, db_default=0)
    bounced_count = models.IntegerField(db_column="bouncedCount", default=0, db_default=0)
    complained_count = models.IntegerField(db_column="complainedCount", default=0, db_default=0)
    unsubscribed_count = models.IntegerField(db_column="unsubscribedCount", default=0, db_default=0)
    untracked_count = models.IntegerField(db_column="untrackedCount", default=0, db_default=0)
    archived = models.BooleanField(default=False, db_default=False)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="campaigns", db_column="projectId", db_index=False)
    sent_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="sentAt")
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "campaigns"
        indexes = [
            models.Index(fields=["project", "status"]),
            models.Index(fields=["project", "archived", "created_at"]),
            models.Index(fields=["scheduled_for"]),
            models.Index(fields=["segment"]),
            GinIndex(fields=["audience_condition"], name="campaigns_audienceCon_54711e6d", opclasses=["jsonb_ops"]),
        ]


class Workflow(models.Model):
    id = models.TextField(primary_key=True, default=uuid4_str)
    name = models.TextField()
    description = models.TextField(null=True)
    enabled = models.BooleanField(default=False, db_default=False)
    trigger_type = models.TextField(choices=WorkflowTriggerType.choices, db_column="triggerType")
    trigger_config = models.JSONField(null=True, db_column="triggerConfig")
    allow_reentry = models.BooleanField(db_column="allowReentry", default=False, db_default=False)
    throttle_window_seconds = models.IntegerField(null=True, db_column="throttleWindowSeconds")
    throttle_key = models.TextField(null=True, db_column="throttleKey")
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="workflows", db_column="projectId", db_index=False)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "workflows"
        indexes = [
            models.Index(fields=["project"]),
            models.Index(fields=["project", "enabled"]),
        ]


class WorkflowStep(models.Model):
    id = models.TextField(primary_key=True, default=uuid4_str)
    type = models.TextField(choices=WorkflowStepType.choices)
    name = models.TextField()
    position = models.JSONField()
    config = models.JSONField()
    workflow = models.ForeignKey("Workflow", on_delete=models.CASCADE, related_name="steps", db_column="workflowId", db_index=False)
    template = models.ForeignKey("Template", on_delete=models.SET_NULL, related_name="workflow_steps", db_column="templateId", null=True, db_index=False)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "workflow_steps"
        indexes = [
            models.Index(fields=["workflow"]),
            models.Index(fields=["template"]),
        ]


class WorkflowTransition(models.Model):
    id = models.TextField(primary_key=True, default=uuid4_str)
    from_step = models.ForeignKey("WorkflowStep", on_delete=models.CASCADE, related_name="outgoing_transitions", db_column="fromStepId", db_index=False)
    to_step = models.ForeignKey("WorkflowStep", on_delete=models.CASCADE, related_name="incoming_transitions", db_column="toStepId", db_index=False)
    condition = models.JSONField(null=True)
    priority = models.IntegerField(default=0, db_default=0)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "workflow_transitions"
        indexes = [
            models.Index(fields=["from_step"]),
            models.Index(fields=["to_step"]),
        ]


class WorkflowExecution(models.Model):
    id = models.TextField(primary_key=True, default=uuid4_str)
    workflow = models.ForeignKey("Workflow", on_delete=models.CASCADE, related_name="executions", db_column="workflowId", db_index=False)
    contact = models.ForeignKey("Contact", on_delete=models.CASCADE, related_name="workflow_executions", db_column="contactId", db_index=False)
    status = models.TextField(choices=WorkflowExecutionStatus.choices, default=WorkflowExecutionStatus.RUNNING, db_default=WorkflowExecutionStatus.RUNNING)
    current_step = models.ForeignKey("WorkflowStep", on_delete=models.SET_NULL, related_name="current_workflow_executions", db_column="currentStepId", null=True, db_index=False)
    exit_reason = models.TextField(null=True, db_column="exitReason")
    context = models.JSONField(null=True)
    started_at = UtcDateTimeField(db_column_type="timestamp(3)", db_column="startedAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    completed_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="completedAt")
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "workflow_executions"
        indexes = [
            models.Index(fields=["workflow", "contact"]),
            models.Index(fields=["workflow", "status"]),
            models.Index(fields=["contact", "status"]),
            models.Index(fields=["status", "current_step"]),
        ]


class WorkflowStepExecution(models.Model):
    id = models.TextField(primary_key=True, default=uuid4_str)
    execution = models.ForeignKey("WorkflowExecution", on_delete=models.CASCADE, related_name="step_executions", db_column="executionId", db_index=False)
    step = models.ForeignKey("WorkflowStep", on_delete=models.CASCADE, related_name="executions", db_column="stepId", db_index=False)
    status = models.TextField(choices=StepExecutionStatus.choices, default=StepExecutionStatus.PENDING, db_default=StepExecutionStatus.PENDING)
    scheduled_for = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="scheduledFor")
    execute_after = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="executeAfter")
    output = models.JSONField(null=True)
    error = models.TextField(null=True)
    started_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="startedAt")
    completed_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="completedAt")
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "workflow_step_executions"
        indexes = [
            models.Index(fields=["execution", "status"]),
            models.Index(fields=["step"]),
            models.Index(fields=["status", "scheduled_for"]),
            models.Index(fields=["scheduled_for"]),
        ]


class Email(models.Model):
    id = models.TextField(primary_key=True, default=uuid4_str)
    contact = models.ForeignKey("Contact", on_delete=models.CASCADE, related_name="emails", db_column="contactId", db_index=False)
    to_name = models.TextField(null=True, db_column="toName")
    subject = models.TextField()
    body = models.TextField()
    from_field = models.TextField(db_column="from")
    from_name = models.TextField(null=True, db_column="fromName")
    reply_to = models.TextField(null=True, db_column="replyTo")
    headers = models.JSONField(null=True)
    attachments = models.JSONField(null=True)
    message_id = models.TextField(null=True, unique=True, db_column="messageId")
    source_type = models.TextField(choices=EmailSourceType.choices, db_column="sourceType")
    template = models.ForeignKey("Template", on_delete=models.SET_NULL, related_name="emails", db_column="templateId", null=True, db_index=False)
    campaign = models.ForeignKey("Campaign", on_delete=models.CASCADE, related_name="emails", db_column="campaignId", null=True, db_index=False)
    workflow_execution = models.ForeignKey("WorkflowExecution", on_delete=models.CASCADE, related_name="emails", db_column="workflowExecutionId", null=True, db_index=False)
    workflow_step_execution = models.ForeignKey("WorkflowStepExecution", on_delete=models.CASCADE, related_name="emails", db_column="workflowStepExecutionId", null=True, db_index=False)
    tracking_override = models.BooleanField(null=True, db_column="trackingOverride")
    """The `tracking` field of the `POST /v1/send` call that created this email. Null leaves the
    decision to the template (or campaign), then the project's TrackingMode.
    """
    tracked = models.BooleanField(null=True)
    """Whether this email went out with open and click tracking, stamped when SES accepts it, so
    later setting changes do not rewrite history. Null until it is sent, and for emails sent
    before this was recorded; reports count those as tracked.
    """
    status = models.TextField(choices=EmailStatus.choices, default=EmailStatus.PENDING, db_default=EmailStatus.PENDING)
    scheduled_for = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="scheduledFor")
    """When a transactional email sent with `delivery.at` is due. Only meaningful while the
    status is SCHEDULED; the delayed queue job is the timer and the scheduled-email sweep
    re-queues any row still SCHEDULED past this time. The partial index on SCHEDULED rows
    is built by the background index builder, not a migration (see background-index-builder.ts).
    """
    sent_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="sentAt")
    delivered_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="deliveredAt")
    opened_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="openedAt")
    clicked_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="clickedAt")
    bounced_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="bouncedAt")
    complained_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="complainedAt")
    unsubscribed_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="unsubscribedAt")
    """When the recipient opted out from this email (unsubscribe or snooze). Only set for
    opt-outs attributed to a campaign email and counted in `Campaign.unsubscribedCount`,
    in the same transaction, so the stamped rows are the list behind that figure. Indexed
    by a partial index built in the background (see background-index-builder.ts).
    """
    opens = models.IntegerField(default=0, db_default=0)
    clicks = models.IntegerField(default=0, db_default=0)
    simulated = models.BooleanField(default=False, db_default=False)
    """The address handed to SES belonged to the mailbox simulator
    (`@simulator.amazonses.com`), stamped at send time from the address actually used --
    which is the recipient override when one is set, not necessarily `contact.email`.

    AWS itself excludes simulator mail from bounce rates, complaint rates, sending quotas
    and reputation metrics, so Plunk's security rates exclude it from both the numerator
    and the denominator. The events themselves are untouched: the webhook fires, the
    activity feed shows the bounce, the contact is still suppressed.
    """
    error = models.TextField(null=True)
    api_key_id = models.TextField(null=True, db_column="apiKeyId")
    """The API key behind a transactional send (`/v1/send` or SMTP). No foreign key: key rows are
    never deleted. Not indexed yet.
    """
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="emails", db_column="projectId", db_index=False)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "emails"
        indexes = [
            models.Index(fields=["project", "contact"]),
            models.Index(fields=["contact"]),
            models.Index(fields=["campaign"]),
            models.Index(fields=["campaign", "status"]),
            models.Index(fields=["workflow_execution"]),
            models.Index(fields=["workflow_step_execution"]),
            models.Index(fields=["status"]),
            models.Index(fields=["created_at"]),
            models.Index(fields=["project", "source_type", "created_at"]),
            models.Index(fields=["contact", "opened_at"]),
            models.Index(fields=["contact", "clicked_at"]),
            models.Index(fields=["contact", "bounced_at"]),
            models.Index(fields=["contact", "complained_at"]),
        ]


class Event(models.Model):
    id = models.TextField(primary_key=True, default=uuid4_str)
    name = models.TextField()
    data = models.JSONField(null=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="events", db_column="projectId", db_index=False)
    contact = models.ForeignKey("Contact", on_delete=models.CASCADE, related_name="events", db_column="contactId", null=True, db_index=False)
    email = models.ForeignKey("Email", on_delete=models.CASCADE, related_name="events", db_column="emailId", null=True, db_index=False)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))

    class Meta:
        db_table = "events"
        indexes = [
            models.Index(fields=["project", "name"]),
            models.Index(fields=["contact"]),
            models.Index(fields=["email"]),
            models.Index(fields=["created_at"]),
            models.Index(fields=["project", "contact", "name", "created_at"]),
            models.Index(fields=["contact", "name", "created_at"]),
            models.Index(fields=["project", "name", "created_at"]),
            models.Index(fields=["contact", "created_at"]),
            GinIndex(fields=["data"], name="events_data_idx", opclasses=["jsonb_ops"]),
        ]


class IdempotencyKey(models.Model):
    id = models.TextField(primary_key=True, default=uuid4_str)
    key = models.TextField()
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="idempotency_keys", db_column="projectId", db_index=False)
    method = models.TextField()
    path = models.TextField()
    status_code = models.IntegerField(null=True, db_column="statusCode")
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    expires_at = UtcDateTimeField(db_column_type="timestamp(3)", db_column="expiresAt")

    class Meta:
        db_table = "idempotency_keys"
        constraints = [
            models.UniqueConstraint(fields=["project", "key"], name="idempotency_keys_projectId_key_key"),
        ]
        indexes = [
            models.Index(fields=["expires_at"]),
        ]


class ThrottleClaim(models.Model):
    """One transactional notification held for one recipient (or for the whole project) by a
    send with `delivery.throttle`. While it is held, the same notification is not sent again.

    The claim is taken by inserting (or taking over an expired) row, so the unique constraint
    decides the race between concurrent sends, like `IdempotencyKey`. It is held from the
    moment the send is accepted, re-anchored to the real send time once SES has the message,
    and released when the email never gets there (cancelled, or failed before sending).
    """

    id = models.TextField(primary_key=True, default=uuid4_str)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="throttle_claims", db_column="projectId", db_index=False)
    key = models.TextField()
    recipient_key = models.TextField(db_column="recipientKey")
    contact = models.ForeignKey("Contact", on_delete=models.CASCADE, related_name="throttle_claims", db_column="contactId", null=True, db_index=False)
    email_id = models.TextField(null=True, db_column="emailId")
    workflow = models.ForeignKey("Workflow", on_delete=models.CASCADE, related_name="throttle_claims", db_column="workflowId", null=True, db_index=False)
    window_seconds = models.IntegerField(null=True, db_column="windowSeconds")
    expires_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="expiresAt")
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "throttle_claims"
        constraints = [
            models.UniqueConstraint(fields=["project", "key", "recipient_key"], name="throttle_claims_projectId_key_recipientKey_key"),
        ]
        indexes = [
            models.Index(fields=["email_id"]),
            models.Index(fields=["workflow"]),
            models.Index(fields=["contact"]),
            models.Index(fields=["expires_at"]),
        ]


class ApiKey(models.Model):
    """A secret API key. Only the sha256 of the key is stored; the key itself is shown once. Rows are
    never deleted: revoked keys keep who revoked them and why, and requests and emails point here.
    """

    id = models.TextField(primary_key=True, default=uuid4_str)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="api_keys", db_column="projectId", db_index=False)
    name = models.TextField()
    hash = models.TextField(unique=True)
    last_four = models.TextField(db_column="lastFour")
    format = models.TextField(choices=ApiKeyFormat.choices)
    full_access = models.BooleanField(db_column="fullAccess", default=True, db_default=True)
    """fullAccess ignores `permissions` and includes future resources. Otherwise `permissions` maps
    resource -> "read" | "write"; a missing resource means no access.
    """
    permissions = models.JSONField(default=dict)
    domain_restricted = models.BooleanField(db_column="domainRestricted", default=False, db_default=False)
    """A separate flag so deleting the last allowed domain blocks the key instead of opening it up"""
    expires_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="expiresAt")
    expiry_warned_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="expiryWarnedAt")
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    created_by = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="api_keys_created", db_column="createdById", null=True, db_index=False)
    created_by_email = models.TextField(null=True, db_column="createdByEmail")
    last_used_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="lastUsedAt")
    revoked_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="revokedAt")
    revoked_by = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="api_keys_revoked", db_column="revokedById", null=True, db_index=False)
    revoked_by_email = models.TextField(null=True, db_column="revokedByEmail")
    revoke_reason = models.TextField(null=True, db_column="revokeReason")
    replaced_by = models.OneToOneField("self", on_delete=models.SET_NULL, related_name="replaces", db_column="replacedById", null=True)
    """Set on the old key when it is rolled"""
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "api_keys"
        indexes = [
            models.Index(fields=["project", "revoked_at"]),
            models.Index(fields=["expires_at"]),
        ]


class ApiKeyDomain(models.Model):
    pk = models.CompositePrimaryKey("api_key_id", "domain_id")
    api_key = models.ForeignKey("ApiKey", on_delete=models.CASCADE, related_name="domains", db_column="apiKeyId", db_index=False)
    domain = models.ForeignKey("Domain", on_delete=models.CASCADE, related_name="api_keys", db_column="domainId", db_index=False)

    class Meta:
        db_table = "api_key_domains"
        indexes = [
            models.Index(fields=["domain"]),
        ]


class OauthRecord(models.Model):
    """What the OAuth server behind the hosted MCP endpoint stores: clients, grants, codes and tokens.
    `id` is "<model>:<sha256 of the token or id>", so a copy of this table contains no usable token.
    """

    id = models.TextField(primary_key=True, default=None)
    model = models.TextField()
    payload = models.JSONField()
    grant_id = models.TextField(null=True, db_column="grantId")
    expires_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="expiresAt")
    consumed_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="consumedAt")
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))

    class Meta:
        db_table = "oauth_records"
        indexes = [
            models.Index(fields=["grant_id"]),
            models.Index(fields=["expires_at"]),
        ]


class McpConnection(models.Model):
    """An AI app a user signed in to Plunk from, and what they allowed it to do. Their own role in each
    project still applies on top, and is checked on every request.
    """

    id = models.TextField(primary_key=True, default=uuid4_str)
    grant_id = models.TextField(unique=True, db_column="grantId")
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="mcp_connections", db_column="userId", db_index=False)
    client_id = models.TextField(db_column="clientId")
    client_name = models.TextField(db_column="clientName")
    all_projects = models.BooleanField(db_column="allProjects", default=False, db_default=False)
    """allProjects includes projects the user joins or creates later. Otherwise only `projects`."""
    read_only = models.BooleanField(db_column="readOnly", default=False, db_default=False)
    can_create_projects = models.BooleanField(db_column="canCreateProjects", default=False, db_default=False)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    last_used_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="lastUsedAt")
    revoked_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True, db_column="revokedAt")

    class Meta:
        db_table = "mcp_connections"
        indexes = [
            models.Index(fields=["user", "revoked_at"]),
            models.Index(fields=["client_id"]),
        ]


class McpConnectionProject(models.Model):
    pk = models.CompositePrimaryKey("connection_id", "project_id")
    connection = models.ForeignKey("McpConnection", on_delete=models.CASCADE, related_name="projects", db_column="connectionId", db_index=False)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="mcp_connections", db_column="projectId", db_index=False)

    class Meta:
        db_table = "mcp_connection_projects"
        indexes = [
            models.Index(fields=["project"]),
        ]


class ApiRequest(models.Model):
    id = models.TextField(primary_key=True, default=None)
    method = models.TextField()
    path = models.TextField()
    status_code = models.IntegerField(db_column="statusCode")
    duration = models.IntegerField()
    project = models.ForeignKey("Project", on_delete=models.SET_NULL, related_name="api_requests", db_column="projectId", null=True, db_index=False)
    user_id = models.TextField(null=True, db_column="userId")
    auth_type = models.TextField(null=True, db_column="authType")
    api_key_id = models.TextField(null=True, db_column="apiKeyId")
    """Secret key that made the request. No foreign key: key rows are never deleted. Its index
    (apiKeyId, createdAt DESC) is built by the background index builder.
    """
    mcp_connection_id = models.TextField(null=True, db_column="mcpConnectionId")
    """AI app connection that made the request. No foreign key, like apiKeyId."""
    ip = models.TextField(null=True)
    user_agent = models.TextField(null=True, db_column="userAgent")
    error_code = models.TextField(null=True, db_column="errorCode")
    error_message = models.TextField(null=True, db_column="errorMessage")
    request_size = models.IntegerField(null=True, db_column="requestSize")
    response_size = models.IntegerField(null=True, db_column="responseSize")
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))

    class Meta:
        db_table = "api_requests"
        indexes = [
            models.Index(fields=["project", "-created_at"]),
            models.Index(fields=["user_id", "-created_at"]),
            models.Index(fields=["status_code", "-created_at"]),
            models.Index(fields=["path", "-created_at"]),
            models.Index(fields=["-created_at"]),
            models.Index(fields=["project", "status_code", "-created_at"]),
        ]
