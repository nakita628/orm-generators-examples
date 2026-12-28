import json
import uuid
from datetime import datetime
from datetime import timezone as dt_timezone
from typing import Any, TypeVar

import cuid  # type: ignore[import-untyped, unused-ignore]
from django.conf import settings
from django.contrib.postgres.fields import ArrayField
from django.contrib.postgres.indexes import GinIndex, HashIndex
from django.core.exceptions import FieldError
from django.db import models
from django.db.backends.base.base import BaseDatabaseWrapper
from django.db.models import functions as db_functions
from django.db.models.expressions import RawSQL
from django.utils import timezone


class NativeCharField(models.CharField):  # type: ignore[type-arg]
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


class NativeDateTimeField(models.DateTimeField):  # type: ignore[type-arg]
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


class EnumArrayField(ArrayField):  # type: ignore[type-arg]
    def __init__(self, base_field: Any, db_enum: str, **kwargs: Any) -> None:
        self.db_enum = db_enum
        super().__init__(base_field, **kwargs)

    def deconstruct(self) -> Any:
        name, path, args, kwargs = super().deconstruct()
        kwargs["db_enum"] = self.db_enum
        return name, path, args, kwargs

    def db_type(self, connection: BaseDatabaseWrapper) -> str:
        return f"{self.db_enum}[]"

    def cast_db_type(self, connection: BaseDatabaseWrapper) -> str:
        return self.db_type(connection)

    def select_format(self, compiler: Any, sql: str, params: Any) -> Any:
        return f"{sql}::text[]", params


class PlainJSONField(models.JSONField):
    def db_type(self, connection: BaseDatabaseWrapper) -> str | None:
        return "json" if connection.vendor == "postgresql" else super().db_type(connection)

    def from_db_value(self, value: Any, expression: Any, connection: BaseDatabaseWrapper) -> Any:
        if connection.vendor != "postgresql":
            return super().from_db_value(value, expression, connection)
        return value

    def get_db_prep_value(self, value: Any, connection: BaseDatabaseWrapper, prepared: bool = False) -> Any:
        if connection.vendor != "postgresql":
            return super().get_db_prep_value(value, connection, prepared)
        if not prepared:
            value = self.get_prep_value(value)
        return json.dumps(value, cls=self.encoder, ensure_ascii=False, separators=(",", ":"))

    def get_lookup(self, lookup_name: str) -> Any:
        lookup = super().get_lookup(lookup_name)
        if lookup is None:
            return None
        if lookup_name == "in":
            return lambda lhs, rhs: lookup(db_functions.Cast(lhs, models.JSONField()), self.as_jsonb_list(rhs))
        return lambda lhs, rhs: lookup(db_functions.Cast(lhs, models.JSONField()), PlainJSONField.as_jsonb(rhs))

    def get_transform(self, lookup_name: str) -> Any:
        transform = super().get_transform(lookup_name)
        return None if transform is None else lambda lhs: transform(db_functions.Cast(lhs, models.JSONField()))

    @staticmethod
    def output_field_of(value: Any) -> Any:
        if not isinstance(value, (models.Expression, models.Subquery)):
            return None
        try:
            return value.output_field
        except FieldError:
            return None

    @staticmethod
    def as_jsonb(value: Any) -> Any:
        if isinstance(PlainJSONField.output_field_of(value), PlainJSONField):
            return db_functions.Cast(value, models.JSONField())
        return value

    def as_jsonb_list(self, value: Any) -> Any:
        if not isinstance(value, (list, tuple)) or not any(hasattr(v, "resolve_expression") for v in value):
            return value
        return [
            PlainJSONField.as_jsonb(v)
            if hasattr(v, "resolve_expression")
            else db_functions.Cast(models.Value(v, output_field=self), models.JSONField())
            for v in value
        ]


_M = TypeVar("_M", bound=models.Model)


class AutoNowQuerySet(models.QuerySet[_M]):
    def update(self, **kwargs: Any) -> int:
        for field in self.model._meta.concrete_fields:
            if getattr(field, "auto_now", False):
                kwargs.setdefault(field.name, getattr(field, "stamp", timezone.now)())
        return super().update(**kwargs)


def uuid4_str() -> str:
    return str(uuid.uuid4())


def cuid_str() -> str:
    return str(cuid.cuid())


def now_milliseconds() -> datetime:
    now = timezone.now()
    return now.replace(microsecond=now.microsecond // 1000 * 1000)


def gateway_spend_limit_alert_thresholds_default() -> list[int]:
    return [100]


def job_configuration_time_scope_default() -> list[str]:
    return ["NEW"]


def evaluation_rule_time_scope_default() -> list[str]:
    return ["NEW"]


def blob_storage_integration_export_field_groups_default() -> list[str]:
    return ["core", "basic", "time", "io", "metadata", "model", "usage", "prompt", "metrics", "tools", "trace_context"]


def report_version_layout_default() -> dict[str, Any]:
    return {"kind": "default"}


class ApiKeyScope(models.TextChoices):
    ORGANIZATION = "ORGANIZATION"
    PROJECT = "PROJECT"
    USER = "USER"


class SystemRole(models.TextChoices):
    OWNER = "OWNER"
    ADMIN = "ADMIN"
    MEMBER = "MEMBER"
    VIEWER = "VIEWER"
    NONE = "NONE"
    LEGACY_PROJECT_API_KEY = "LEGACY_PROJECT_API_KEY"
    LEGACY_ORGANIZATION_API_KEY = "LEGACY_ORGANIZATION_API_KEY"
    SCORES_INGEST = "SCORES_INGEST"
    INGEST = "INGEST"
    AI_GATEWAY = "AI_GATEWAY"
    AI_GATEWAY_INFERENCE = "AI_GATEWAY_INFERENCE"
    APPLICATION = "APPLICATION"


class GatewayIngestionMode(models.TextChoices):
    NONE = "none"
    USAGE = "usage"
    FULL = "full"


class GatewayProvider(models.TextChoices):
    OPENAI = "openai"
    ANTHROPIC = "anthropic"
    BEDROCK = "bedrock"
    OPENROUTER = "openrouter"
    XAI = "xai"
    VERCEL = "vercel"
    AZURE = "azure"
    GOOGLE_AI_STUDIO = "google_ai_studio"
    VERTEX = "vertex"
    ALIBABA_CLOUD = "alibaba_cloud"


class GatewayConnectionStatus(models.TextChoices):
    ENABLED = "enabled"
    DISABLED = "disabled"
    ERROR = "error"


class GatewaySpendLimitScope(models.TextChoices):
    API_KEY = "API_KEY"
    USER = "USER"
    GROUP = "GROUP"
    GROUP_MEMBER_DEFAULT = "GROUP_MEMBER_DEFAULT"
    API_KEY_DEFAULT = "API_KEY_DEFAULT"
    USER_DEFAULT = "USER_DEFAULT"
    ORGANIZATION = "ORGANIZATION"


class GatewaySpendLimitInterval(models.TextChoices):
    DAILY = "DAILY"
    WEEKLY = "WEEKLY"
    MONTHLY = "MONTHLY"
    TOTAL = "TOTAL"


class GatewaySpendLimitAlertType(models.TextChoices):
    WARNING = "WARNING"
    EXCEEDED = "EXCEEDED"


class GatewayGuardrailType(models.TextChoices):
    REGEX = "REGEX"
    BEDROCK = "BEDROCK"
    OPENAI_MODERATION = "OPENAI_MODERATION"
    LAKERA = "LAKERA"
    DECISION_MODEL = "DECISION_MODEL"


class GatewayGuardrailAction(models.TextChoices):
    BLOCK = "BLOCK"
    LOG = "LOG"
    REDACT = "REDACT"
    ENFORCE = "ENFORCE"


class GatewayGuardrailScope(models.TextChoices):
    LAST_TURN = "LAST_TURN"
    ENTIRE_INPUT = "ENTIRE_INPUT"
    OUTPUT = "OUTPUT"
    LAST_TURN_AND_OUTPUT = "LAST_TURN_AND_OUTPUT"
    ENTIRE_INPUT_AND_OUTPUT = "ENTIRE_INPUT_AND_OUTPUT"


class GatewayGuardrailTarget(models.TextChoices):
    LAST_TURN = "LAST_TURN"
    ENTIRE_INPUT = "ENTIRE_INPUT"
    OUTPUT = "OUTPUT"
    TOOL_CALL_ARGUMENTS = "TOOL_CALL_ARGUMENTS"
    TOOL_CALL_RESULTS = "TOOL_CALL_RESULTS"


class GatewayGuardrailAssignmentScope(models.TextChoices):
    ORGANIZATION = "ORGANIZATION"
    API_KEY = "API_KEY"
    USER = "USER"
    GROUP = "GROUP"


class GatewayModelAccessAssignmentScope(models.TextChoices):
    ORGANIZATION = "ORGANIZATION"
    GROUP = "GROUP"
    USER = "USER"
    API_KEY = "API_KEY"


class GatewayReasoningLevel(models.TextChoices):
    MINIMAL = "MINIMAL"
    LOW = "LOW"
    MEDIUM = "MEDIUM"
    HIGH = "HIGH"
    XHIGH = "XHIGH"
    MAX = "MAX"


class GatewayPolicyType(models.TextChoices):
    MODEL_ACCESS = "MODEL_ACCESS"
    MODEL_RATE_LIMIT = "MODEL_RATE_LIMIT"
    MCP_ACCESS = "MCP_ACCESS"


class GatewayPolicyAssignmentScope(models.TextChoices):
    ORGANIZATION = "ORGANIZATION"
    GROUP = "GROUP"
    USER = "USER"
    API_KEY = "API_KEY"


class GatewayMcpAuthType(models.TextChoices):
    NONE = "NONE"
    API_KEY_SHARED = "API_KEY_SHARED"
    API_KEY_USER = "API_KEY_USER"
    OAUTH_USER = "OAUTH_USER"
    OAUTH_CLIENT_CREDENTIALS = "OAUTH_CLIENT_CREDENTIALS"


class GatewayMcpCapability(models.TextChoices):
    TOOLS = "TOOLS"
    PROMPTS = "PROMPTS"
    RESOURCES = "RESOURCES"


class GatewayMcpServerType(models.TextChoices):
    REMOTE = "REMOTE"
    VIRTUAL = "VIRTUAL"


class InAppAgentConversationVisibilityScope(models.TextChoices):
    PERSONAL = "PERSONAL"
    PROJECT = "PROJECT"


class HaloAutomationTriggerType(models.TextChoices):
    SCHEDULE = "SCHEDULE"


class GroupSource(models.TextChoices):
    SCIM = "SCIM"
    MANUAL = "MANUAL"


class Role(models.TextChoices):
    OWNER = "OWNER"
    ADMIN = "ADMIN"
    MEMBER = "MEMBER"
    VIEWER = "VIEWER"
    NONE = "NONE"
    AI_GATEWAY = "AI_GATEWAY"


class ScoreConfigDataType(models.TextChoices):
    CATEGORICAL = "CATEGORICAL"
    NUMERIC = "NUMERIC"
    BOOLEAN = "BOOLEAN"
    TEXT = "TEXT"


class AnnotationQueueStatus(models.TextChoices):
    PENDING = "PENDING"
    COMPLETED = "COMPLETED"


class AnnotationQueueObjectType(models.TextChoices):
    TRACE = "TRACE"
    OBSERVATION = "OBSERVATION"
    SESSION = "SESSION"


class DatasetStatus(models.TextChoices):
    ACTIVE = "ACTIVE"
    ARCHIVED = "ARCHIVED"


class CommentObjectType(models.TextChoices):
    TRACE = "TRACE"
    OBSERVATION = "OBSERVATION"
    SESSION = "SESSION"
    PROMPT = "PROMPT"


class NotificationChannel(models.TextChoices):
    EMAIL = "EMAIL"


class NotificationType(models.TextChoices):
    COMMENT_MENTION = "COMMENT_MENTION"


class ModelScope(models.TextChoices):
    LANGFUSE = "LANGFUSE"
    ORGANIZATION = "ORGANIZATION"
    PROJECT = "PROJECT"


class AuditLogRecordType(models.TextChoices):
    USER = "USER"
    API_KEY = "API_KEY"


class EvalTemplateType(models.TextChoices):
    LLM_AS_JUDGE = "LLM_AS_JUDGE"
    CODE = "CODE"
    DECISION_MODEL = "DECISION_MODEL"
    FACET = "FACET"


class EvalTemplateSourceCodeLanguage(models.TextChoices):
    PYTHON = "PYTHON"
    TYPESCRIPT = "TYPESCRIPT"


class EvaluatorSourceCodeLanguage(models.TextChoices):
    PYTHON = "PYTHON"
    TYPESCRIPT = "TYPESCRIPT"


class JobType(models.TextChoices):
    EVAL = "EVAL"


class JobConfigState(models.TextChoices):
    ACTIVE = "ACTIVE"
    INACTIVE = "INACTIVE"


class EvaluatorBlockReason(models.TextChoices):
    LLM_CONNECTION_AUTH_INVALID = "LLM_CONNECTION_AUTH_INVALID"
    LLM_CONNECTION_BILLING_EXHAUSTED = "LLM_CONNECTION_BILLING_EXHAUSTED"
    LLM_CONNECTION_ENDPOINT_UNREACHABLE = "LLM_CONNECTION_ENDPOINT_UNREACHABLE"
    LLM_CONNECTION_MISSING = "LLM_CONNECTION_MISSING"
    DEFAULT_EVAL_MODEL_MISSING = "DEFAULT_EVAL_MODEL_MISSING"
    EVAL_MODEL_CONFIG_INVALID = "EVAL_MODEL_CONFIG_INVALID"
    EVAL_MODEL_UNAVAILABLE = "EVAL_MODEL_UNAVAILABLE"
    PROVIDER_ACCOUNT_NOT_READY = "PROVIDER_ACCOUNT_NOT_READY"


class JobExecutionStatus(models.TextChoices):
    COMPLETED = "COMPLETED"
    ERROR = "ERROR"
    PENDING = "PENDING"
    CANCELLED = "CANCELLED"
    DELAYED = "DELAYED"


class BlobStorageIntegrationFileType(models.TextChoices):
    JSON = "JSON"
    CSV = "CSV"
    JSONL = "JSONL"
    PARQUET = "PARQUET"


class BlobStorageIntegrationType(models.TextChoices):
    S3 = "S3"
    S3_COMPATIBLE = "S3_COMPATIBLE"
    AZURE_BLOB_STORAGE = "AZURE_BLOB_STORAGE"
    GOOGLE_CLOUD_STORAGE = "GOOGLE_CLOUD_STORAGE"


class ExternalMediaStorageIntegrationType(models.TextChoices):
    S3 = "S3"
    S3_COMPATIBLE = "S3_COMPATIBLE"


class StorageIntegrationAuthType(models.TextChoices):
    ACCESS_KEYS = "ACCESS_KEYS"
    ROLE_ARN = "ROLE_ARN"


class BlobStorageIntegrationScope(models.TextChoices):
    PROJECT = "PROJECT"
    ORGANIZATION = "ORGANIZATION"


class BlobStorageExportMode(models.TextChoices):
    FULL_HISTORY = "FULL_HISTORY"
    FROM_TODAY = "FROM_TODAY"
    FROM_CUSTOM_DATE = "FROM_CUSTOM_DATE"


class AnalyticsIntegrationExportSource(models.TextChoices):
    TRACES_OBSERVATIONS = "TRACES_OBSERVATIONS"
    TRACES_OBSERVATIONS_EVENTS = "TRACES_OBSERVATIONS_EVENTS"
    EVENTS = "EVENTS"


class MediaAssociationOrigin(models.TextChoices):
    UNKNOWN = "UNKNOWN"
    CLIENT_UPLOAD = "CLIENT_UPLOAD"
    INGESTION_MEDIA_EXTRACTION = "INGESTION_MEDIA_EXTRACTION"
    INGESTION_FIELD_OVERFLOW = "INGESTION_FIELD_OVERFLOW"


class DashboardWidgetViews(models.TextChoices):
    TRACES = "TRACES"
    OBSERVATIONS = "OBSERVATIONS"
    SCORES_NUMERIC = "SCORES_NUMERIC"
    SCORES_CATEGORICAL = "SCORES_CATEGORICAL"
    SCORES_BOOLEAN = "SCORES_BOOLEAN"
    BILLABLE_UNITS = "BILLABLE_UNITS"


class DashboardWidgetChartType(models.TextChoices):
    LINE_TIME_SERIES = "LINE_TIME_SERIES"
    AREA_TIME_SERIES = "AREA_TIME_SERIES"
    BAR_TIME_SERIES = "BAR_TIME_SERIES"
    HORIZONTAL_BAR = "HORIZONTAL_BAR"
    VERTICAL_BAR = "VERTICAL_BAR"
    PIE = "PIE"
    NUMBER = "NUMBER"
    HISTOGRAM = "HISTOGRAM"
    PIVOT_TABLE = "PIVOT_TABLE"


class SessionViewMode(models.TextChoices):
    conversational = "conversational"
    list = "list"


class SessionUnmatchedTraces(models.TextChoices):
    show = "show"
    hide = "hide"


class SessionViewOwnership(models.TextChoices):
    PRIVATE = "PRIVATE"
    PROJECT = "PROJECT"


class ActionType(models.TextChoices):
    WEBHOOK = "WEBHOOK"
    SLACK = "SLACK"
    GITHUB_DISPATCH = "GITHUB_DISPATCH"
    PAGERDUTY = "PAGERDUTY"


class ActionExecutionStatus(models.TextChoices):
    COMPLETED = "COMPLETED"
    ERROR = "ERROR"
    PENDING = "PENDING"
    CANCELLED = "CANCELLED"


class MonitorThresholdOperator(models.TextChoices):
    GT = "GT"
    GTE = "GTE"
    LT = "LT"
    LTE = "LTE"
    EQ = "EQ"
    NEQ = "NEQ"


class MonitorView(models.TextChoices):
    OBSERVATIONS = "OBSERVATIONS"
    SCORES_NUMERIC = "SCORES_NUMERIC"
    SCORES_CATEGORICAL = "SCORES_CATEGORICAL"
    SCORES_BOOLEAN = "SCORES_BOOLEAN"
    BILLABLE_UNITS = "BILLABLE_UNITS"


class MonitorSeverity(models.TextChoices):
    PAUSED = "PAUSED"
    UNKNOWN = "UNKNOWN"
    NO_DATA = "NO_DATA"
    OK = "OK"
    WARNING = "WARNING"
    ALERT = "ALERT"


class MonitorStatus(models.TextChoices):
    PAUSED = "PAUSED"
    ACTIVE = "ACTIVE"
    ERROR_BAD_QUERY = "ERROR_BAD_QUERY"


class SurveyName(models.TextChoices):
    ORG_ONBOARDING = "org_onboarding"
    USER_ONBOARDING = "user_onboarding"
    ORG_CANCELLATION = "org_cancellation"


class EncryptionKeyStatus(models.TextChoices):
    ACTIVE = "ACTIVE"
    DECRYPT_ONLY = "DECRYPT_ONLY"


class ReportVisibility(models.TextChoices):
    PRIVATE = "PRIVATE"
    PROJECT = "PROJECT"


class Account(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="accounts", db_index=False)
    type = models.TextField()
    provider = models.TextField()
    provider_account_id = models.TextField(db_column="providerAccountId")
    refresh_token = models.TextField(null=True)
    access_token = models.TextField(null=True)
    expires_at = models.IntegerField(null=True)
    expires_in = models.IntegerField(null=True)
    ext_expires_in = models.IntegerField(null=True)
    token_type = models.TextField(null=True)
    scope = models.TextField(null=True)
    id_token = models.TextField(null=True)
    session_state = models.TextField(null=True)
    refresh_token_expires_in = models.IntegerField(null=True)
    created_at = models.IntegerField(null=True)

    class Meta:
        db_table = "Account"
        constraints = [
            models.UniqueConstraint(fields=["provider", "provider_account_id"], name="Account_provider_providerAccountId_key"),
        ]
        indexes = [
            models.Index(fields=["user"]),
        ]


class Session(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    session_token = models.TextField(unique=True)
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="sessions", db_index=False)
    expires = UtcDateTimeField(db_column_type="timestamp(3)")

    class Meta:
        db_table = "Session"


class User(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    name = models.TextField(null=True)
    email = models.TextField(null=True, unique=True)
    email_verified = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    password = models.TextField(null=True)
    sessions_expired_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    image = models.TextField(null=True)
    admin = models.BooleanField(default=False, db_default=False)
    v4_beta_enabled = models.BooleanField(default=False, db_default=False)
    support_access = models.JSONField(null=True)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    feature_flags = ArrayField(models.TextField(), default=list, db_default=[])
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "users"


class VerificationToken(models.Model):
    identifier = models.TextField()
    token = models.TextField(primary_key=True, default=None)
    expires = UtcDateTimeField(db_column_type="timestamp(3)")

    class Meta:
        db_table = "verification_tokens"
        constraints = [
            models.UniqueConstraint(fields=["identifier", "token"], name="verification_tokens_identifier_token_key"),
        ]


class Organization(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    name = models.TextField()
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    cloud_config = models.JSONField(null=True)
    metadata = models.JSONField(null=True)
    cloud_billing_cycle_anchor = UtcDateTimeField(db_column_type="timestamp(3)", null=True, default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    cloud_billing_cycle_updated_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    cloud_current_cycle_usage = models.IntegerField(null=True)
    cloud_free_tier_usage_threshold_state = models.TextField(null=True)
    ai_features_enabled = models.BooleanField(default=False, db_default=False)
    ai_telemetry_enabled = models.BooleanField(default=True, db_default=True)
    access_audit_log_enabled = models.BooleanField(default=False, db_default=False)
    public_sharing_disabled = models.BooleanField(default=False, db_default=False)
    feature_flag_org_defaults = ArrayField(models.TextField(), default=list, db_default=[])
    sfdc_org_id = models.TextField(null=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "organizations"


class Project(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    organization = models.ForeignKey("Organization", on_delete=models.CASCADE, related_name="projects", db_column="org_id", db_index=False)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    deleted_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    name = models.TextField()
    retention_days = models.IntegerField(null=True)
    has_traces = models.BooleanField(default=False, db_default=False)
    metadata = models.JSONField(null=True)
    home_dashboard = models.ForeignKey("Dashboard", on_delete=models.SET_NULL, related_name="home_dashboard_projects", null=True, db_index=False)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "projects"
        indexes = [
            models.Index(fields=["organization"]),
        ]


class ApiKey(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    note = models.TextField(null=True)
    public_key = models.TextField(unique=True)
    hashed_secret_key = models.TextField(unique=True)
    fast_hashed_secret_key = models.TextField(null=True, unique=True)
    display_secret_key = models.TextField()
    last_used_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    expires_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    is_in_app_agent_key = models.BooleanField(default=False, db_default=False)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="api_keys", null=True, db_index=False)
    organization = models.ForeignKey("Organization", on_delete=models.CASCADE, related_name="api_key", null=True, db_index=False)
    scope = models.TextField(choices=ApiKeyScope.choices, default=ApiKeyScope.PROJECT, db_default=ApiKeyScope.PROJECT)
    created_by_user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="api_keys_created", null=True, db_index=False)
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="api_keys", null=True, db_index=False)
    created_by_api_key = models.ForeignKey("self", on_delete=models.SET_NULL, related_name="api_keys_created", null=True, db_index=False)

    class Meta:
        db_table = "api_keys"
        indexes = [
            models.Index(fields=["organization"]),
            models.Index(fields=["project"]),
            models.Index(fields=["created_by_api_key"]),
            models.Index(fields=["user", "organization"]),
            models.Index(fields=["public_key"]),
            models.Index(fields=["hashed_secret_key"]),
            models.Index(fields=["fast_hashed_secret_key"]),
        ]


class RoleAssignment(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    owner_id = models.TextField()
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="role_assignments", null=True, db_index=False)
    organization = models.ForeignKey("Organization", on_delete=models.CASCADE, related_name="role_assignments", db_column="org_id", db_index=False)
    principal_id = models.TextField()
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="role_assignments", null=True, db_index=False)
    api_key = models.ForeignKey("ApiKey", on_delete=models.CASCADE, related_name="role_assignments", null=True, db_index=False)
    group = models.ForeignKey("Group", on_delete=models.CASCADE, related_name="role_assignments", null=True, db_index=False)
    role_id = models.TextField()
    system_role = models.TextField(choices=SystemRole.choices)
    expires_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    tags = ArrayField(models.TextField(), default=list, db_default=[])
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "role_assignments"
        constraints = [
            models.UniqueConstraint(fields=["owner_id", "principal_id", "role_id"], name="role_assignments_owner_id_principal_id_role_id_key"),
        ]
        indexes = [
            models.Index(fields=["organization"]),
            models.Index(fields=["project"]),
            models.Index(fields=["principal_id"]),
            models.Index(fields=["user"]),
            models.Index(fields=["api_key"]),
            models.Index(fields=["group"]),
            GinIndex(fields=["tags"], name="role_assignments_tags_idx", opclasses=["array_ops"]),
        ]


class GatewayConfig(models.Model):
    organization = models.OneToOneField("Organization", on_delete=models.CASCADE, related_name="gateway_config", primary_key=True)
    default_ingestion_project = models.ForeignKey("Project", on_delete=models.SET_NULL, related_name="gateway_configs", null=True, db_index=False)
    ingestion_mode = models.TextField(choices=GatewayIngestionMode.choices, default=GatewayIngestionMode.USAGE, db_default=GatewayIngestionMode.USAGE)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "gateway_configs"


class GatewayAiConnection(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    organization = models.ForeignKey("Organization", on_delete=models.CASCADE, related_name="gateway_ai_connections", db_index=False)
    name = models.TextField()
    provider = models.TextField(choices=GatewayProvider.choices)
    encrypted_credential = models.TextField(db_column="encrypted_credentials")
    display_secret = models.TextField(db_column="display_secret_key")
    created_by_id = models.TextField(null=True)
    status = models.TextField(choices=GatewayConnectionStatus.choices, default=GatewayConnectionStatus.ENABLED, db_default=GatewayConnectionStatus.ENABLED)
    allowed_models = models.JSONField(null=True)
    custom_models = models.JSONField(default=list)
    config = models.JSONField(null=True)
    base_url = models.TextField(null=True)
    extra_headers = models.TextField(null=True)
    extra_header_keys = ArrayField(models.TextField(), default=list, db_default=[])
    external_id = models.TextField(null=True)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "gateway_ai_connections"
        constraints = [
            models.UniqueConstraint(fields=["organization", "name"], name="gateway_ai_connections_organization_id_name_key"),
        ]
        indexes = [
            models.Index(fields=["organization", "created_at", "id"]),
            models.Index(fields=["organization", "status", "created_at", "id"]),
        ]


class GatewayApiKeyAssociation(models.Model):
    api_key = models.OneToOneField("ApiKey", on_delete=models.CASCADE, related_name="gateway_association", primary_key=True)
    metadata = models.JSONField(default=dict)
    allowed_models = models.JSONField(null=True)

    class Meta:
        db_table = "gateway_api_key_associations"


class GatewaySpendLimit(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    organization = models.ForeignKey("Organization", on_delete=models.CASCADE, related_name="gateway_spend_limits", db_index=False)
    scope = models.TextField(choices=GatewaySpendLimitScope.choices)
    api_key = models.ForeignKey("ApiKey", on_delete=models.CASCADE, related_name="gateway_spend_limits", null=True, db_index=False)
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="gateway_spend_limits", null=True, db_index=False)
    group = models.ForeignKey("Group", on_delete=models.CASCADE, related_name="gateway_spend_limits", null=True, db_index=False)
    interval = models.TextField(choices=GatewaySpendLimitInterval.choices)
    limit_usd = models.DecimalField(max_digits=65, decimal_places=30)
    alert_thresholds = ArrayField(models.IntegerField(), default=gateway_spend_limit_alert_thresholds_default)
    counting_started_at = UtcDateTimeField(db_column_type="timestamp(3)")
    owner_user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="gateway_spend_limits_owned", null=True, db_index=False)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "gateway_spend_limits"
        constraints = [
            models.UniqueConstraint(fields=["api_key", "interval"], name="gateway_spend_limits_api_key_id_interval_key"),
            models.UniqueConstraint(fields=["organization", "user", "interval"], name="gateway_spend_limits_organization_id_user_id_interval_key"),
            models.UniqueConstraint(fields=["organization", "group", "scope"], name="gateway_spend_limits_organization_id_group_id_scope_key"),
        ]
        indexes = [
            models.Index(fields=["organization"]),
            models.Index(fields=["user"]),
            models.Index(fields=["group"]),
        ]


class GatewaySpendLimitAlert(models.Model):
    """One notification per limit, subject, alert type, threshold, counting start and window, so the gateway may report a limit any number of times."""

    id = models.TextField(primary_key=True, default=cuid_str)
    spend_limit = models.ForeignKey("GatewaySpendLimit", on_delete=models.CASCADE, related_name="alerts", db_index=False)
    subject_id = models.TextField(default="", db_default="")
    type = models.TextField(choices=GatewaySpendLimitAlertType.choices)
    threshold_percent = models.IntegerField(default=100, db_default=100)
    counting_started_at = UtcDateTimeField(db_column_type="timestamp(3)")
    window_start = UtcDateTimeField(db_column_type="timestamp(3)")
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))

    class Meta:
        db_table = "gateway_spend_limit_alerts"
        constraints = [
            models.UniqueConstraint(fields=["spend_limit", "subject_id", "type", "threshold_percent", "counting_started_at", "window_start"], name="gateway_spend_limit_alerts_limit_type_counting_window_key"),
        ]


class GatewayGuardrail(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    organization = models.ForeignKey("Organization", on_delete=models.CASCADE, related_name="gateway_guardrails", db_index=False)
    name = models.TextField()
    type = models.TextField(choices=GatewayGuardrailType.choices, default=GatewayGuardrailType.REGEX, db_default=GatewayGuardrailType.REGEX)
    action = models.TextField(choices=GatewayGuardrailAction.choices)
    scope = models.TextField(choices=GatewayGuardrailScope.choices, default=GatewayGuardrailScope.LAST_TURN, db_default=GatewayGuardrailScope.LAST_TURN)
    targets = EnumArrayField(models.TextField(choices=GatewayGuardrailTarget.choices), db_enum="\"GatewayGuardrailTarget\"", default=list)
    config = models.JSONField(default=dict)
    encrypted_credential = models.TextField(null=True, db_column="encrypted_credentials")
    external_id = models.TextField(null=True)
    redaction_label = models.TextField(null=True)
    created_by_user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="gateway_guardrails_created", db_column="created_by", null=True, db_index=False)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "gateway_guardrails"
        constraints = [
            models.UniqueConstraint(fields=["organization", "name"], name="gateway_guardrails_organization_id_name_key"),
        ]


class GatewayGuardrailAssignment(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    guardrail = models.ForeignKey("GatewayGuardrail", on_delete=models.CASCADE, related_name="assignments", db_index=False)
    organization = models.ForeignKey("Organization", on_delete=models.CASCADE, related_name="gateway_guardrail_assignments", db_index=False)
    scope = models.TextField(choices=GatewayGuardrailAssignmentScope.choices)
    api_key = models.ForeignKey("ApiKey", on_delete=models.CASCADE, related_name="gateway_guardrail_assignments", null=True, db_index=False)
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="gateway_guardrail_assignments", null=True, db_index=False)
    group = models.ForeignKey("Group", on_delete=models.CASCADE, related_name="gateway_guardrail_assignments", null=True, db_index=False)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))

    class Meta:
        db_table = "gateway_guardrail_assignments"
        indexes = [
            models.Index(fields=["organization", "scope"]),
            models.Index(fields=["api_key"]),
            models.Index(fields=["user", "organization"]),
            models.Index(fields=["group", "organization"]),
        ]


class GatewayPolicy(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    organization = models.ForeignKey("Organization", on_delete=models.CASCADE, related_name="gateway_policies", db_index=False)
    type = models.TextField(choices=GatewayPolicyType.choices)
    name = models.TextField()
    config = models.JSONField(default=dict)
    created_by_user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="gateway_policies_created", db_column="created_by", null=True, db_index=False)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "gateway_policies"
        constraints = [
            models.UniqueConstraint(fields=["id", "type"], name="gateway_policies_id_type_key"),
            models.UniqueConstraint(fields=["organization", "type", "name"], name="gateway_policies_organization_id_type_name_key"),
        ]


class GatewayPolicyAssignment(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    policy_id = models.TextField()
    policy_type = models.TextField(choices=GatewayPolicyType.choices)
    organization = models.ForeignKey("Organization", on_delete=models.CASCADE, related_name="gateway_policy_assignments", db_index=False)
    scope = models.TextField(choices=GatewayPolicyAssignmentScope.choices)
    api_key = models.ForeignKey("ApiKey", on_delete=models.CASCADE, related_name="gateway_policy_assignments", null=True, db_index=False)
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="gateway_policy_assignments", null=True, db_index=False)
    group = models.ForeignKey("Group", on_delete=models.CASCADE, related_name="gateway_policy_assignments", null=True, db_index=False)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))

    class Meta:
        db_table = "gateway_policy_assignments"
        indexes = [
            models.Index(fields=["organization"]),
            models.Index(fields=["api_key"]),
            models.Index(fields=["user"]),
            models.Index(fields=["group"]),
        ]


class GatewayVirtualModel(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    organization = models.ForeignKey("Organization", on_delete=models.CASCADE, related_name="gateway_virtual_models", db_index=False)
    slug = models.TextField()
    steps = models.JSONField(default=list)
    created_by_user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="gateway_virtual_models_created", db_column="created_by", null=True, db_index=False)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "gateway_virtual_models"
        constraints = [
            models.UniqueConstraint(fields=["organization", "slug"], name="gateway_virtual_models_organization_id_slug_key"),
        ]
        indexes = [
            models.Index(fields=["organization"]),
        ]


class GatewayMcpServer(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    organization = models.ForeignKey("Organization", on_delete=models.CASCADE, related_name="gateway_mcp_servers", db_index=False)
    type = models.TextField(choices=GatewayMcpServerType.choices, default=GatewayMcpServerType.REMOTE, db_default=GatewayMcpServerType.REMOTE)
    name = models.TextField()
    url = models.TextField(null=True)
    auth_type = models.TextField(choices=GatewayMcpAuthType.choices, default=GatewayMcpAuthType.NONE, db_default=GatewayMcpAuthType.NONE)
    auth_header_name = models.TextField(null=True)
    auth_header_prefix = models.TextField(null=True)
    oauth_config = models.JSONField(null=True)
    encrypted_credential = models.TextField(null=True)
    disabled_capabilities = EnumArrayField(models.TextField(choices=GatewayMcpCapability.choices), db_enum="\"GatewayMcpCapability\"", default=list)
    instructions = models.TextField(null=True)
    virtual_sources = models.JSONField(null=True)
    created_by_user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="gateway_mcp_servers_created", db_column="created_by", null=True, db_index=False)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "gateway_mcp_servers"
        constraints = [
            models.UniqueConstraint(fields=["organization", "name"], name="gateway_mcp_servers_organization_id_name_key"),
        ]
        indexes = [
            models.Index(fields=["organization", "created_at", "id"]),
        ]


class GatewayMcpUserCredential(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    organization = models.ForeignKey("Organization", on_delete=models.CASCADE, related_name="gateway_mcp_user_credentials", db_index=False)
    server = models.ForeignKey("GatewayMcpServer", on_delete=models.CASCADE, related_name="user_credentials", db_index=False)
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="gateway_mcp_user_credentials", db_index=False)
    encrypted_credential = models.TextField()
    display_secret_key = models.TextField(null=True)
    expires_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "gateway_mcp_user_credentials"
        constraints = [
            models.UniqueConstraint(fields=["organization", "server", "user"], name="gateway_mcp_user_credentials_org_server_user_key"),
        ]
        indexes = [
            models.Index(fields=["organization", "user"]),
            models.Index(fields=["server"]),
        ]


class HaloAutomation(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="halo_automations", db_index=False)
    creator = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="halo_automations", db_column="created_by_user_id", null=True, db_index=False)
    name = models.TextField()
    instruction = models.TextField()
    schedule_cursor = UtcDateTimeField(db_column_type="timestamp(3)")
    paused_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    deleted_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "halo_automations"
        indexes = [
            models.Index(fields=["project", "creator", "deleted_at"]),
        ]


class HaloAutomationTrigger(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    automation = models.ForeignKey("HaloAutomation", on_delete=models.CASCADE, related_name="triggers", db_index=False)
    type = models.TextField(choices=HaloAutomationTriggerType.choices)
    position = models.IntegerField()
    cron = models.TextField()
    time_zone = models.TextField()

    class Meta:
        db_table = "halo_automation_triggers"
        constraints = [
            models.UniqueConstraint(fields=["automation", "type", "position"], name="halo_automation_triggers_automation_id_type_position_key"),
        ]


class HaloAutomationRun(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    automation = models.ForeignKey("HaloAutomation", on_delete=models.CASCADE, related_name="runs", db_index=False)
    occurrence_key = models.TextField(null=True)
    scheduled_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    manually_triggered_by_user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="manually_triggered_halo_automation_runs", null=True, db_index=False)
    instruction = models.TextField()
    status = models.TextField()
    reason = models.TextField(null=True)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    agent_run_id = models.TextField(null=True)
    agent_run_project_id = models.TextField(null=True)

    class Meta:
        db_table = "halo_automation_runs"
        constraints = [
            models.UniqueConstraint(fields=["automation", "occurrence_key"], name="halo_automation_runs_automation_id_occurrence_key_key"),
            models.UniqueConstraint(fields=["agent_run_id", "agent_run_project_id"], name="halo_automation_runs_agent_run_id_agent_run_project_id_key"),
        ]
        indexes = [
            models.Index(fields=["automation", "created_at", "id"]),
            models.Index(fields=["status", "scheduled_at"]),
        ]


class InAppAgentConversation(models.Model):
    pk = models.CompositePrimaryKey("id", "project_id")
    id = models.TextField()
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="in_app_agent_conversation", db_index=False)
    created_by_user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="in_app_agent_conversations", null=True, db_index=False)
    title = models.TextField(null=True)
    renamed_by_user_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    visibility_scope = models.TextField(choices=InAppAgentConversationVisibilityScope.choices, default=InAppAgentConversationVisibilityScope.PERSONAL, db_default=InAppAgentConversationVisibilityScope.PERSONAL)
    provider_session_id = models.TextField(null=True)
    always_allowed_tools = ArrayField(models.TextField(), default=list, db_default=[])
    deleted_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "in_app_agent_conversations"
        indexes = [
            models.Index(fields=["project", "created_by_user", "deleted_at", "updated_at", "id"]),
            models.Index(fields=["project", "updated_at"]),
        ]


class InAppAgentEvent(models.Model):
    pk = models.CompositePrimaryKey("project_id", "conversation_id", "sequence_number")
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="in_app_agent_event", db_index=False)
    conversation_id = models.TextField()
    run_id = models.TextField()
    sequence_number = models.IntegerField()
    type = models.TextField()
    event = models.JSONField()
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))

    class Meta:
        db_table = "in_app_agent_events"
        indexes = [
            models.Index(fields=["project", "run_id"]),
        ]


class InAppAgentRun(models.Model):
    pk = models.CompositePrimaryKey("id", "project_id")
    id = models.TextField()
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="in_app_agent_run", db_index=False)
    conversation_id = models.TextField()
    triggered_by_user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="in_app_agent_runs", null=True, db_index=False)
    model = models.TextField(null=True)
    mcp_api_key_id = models.TextField(null=True)
    error_code = models.TextField(null=True)
    error_message = models.TextField(null=True)
    finished_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    status = models.TextField(null=True)
    request = models.JSONField(null=True)
    claimed_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    heartbeat_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    cancel_requested_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "in_app_agent_runs"
        indexes = [
            models.Index(fields=["project", "conversation_id", "created_at"]),
            models.Index(fields=["project", "mcp_api_key_id"]),
        ]


class InAppAgentPendingToolApproval(models.Model):
    pk = models.CompositePrimaryKey("project_id", "conversation_id", "tool_call_id")
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="in_app_agent_pending_tool_approval", db_index=False)
    conversation_id = models.TextField()
    tool_call_id = models.TextField()
    approval_fingerprint = models.TextField()
    expires_at = UtcDateTimeField(db_column_type="timestamp(3)")
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "in_app_agent_pending_tool_approvals"
        indexes = [
            models.Index(fields=["expires_at"]),
        ]


class BackgroundMigration(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    name = models.TextField(unique=True)
    script = models.TextField()
    args = models.JSONField()
    state = models.JSONField(default=dict)
    finished_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    failed_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    failed_reason = models.TextField(null=True)
    worker_id = models.TextField(null=True)
    locked_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)

    class Meta:
        db_table = "background_migrations"


class LlmApiKeys(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    provider = models.TextField()
    adapter = models.TextField()
    display_secret_key = models.TextField()
    secret_key = models.TextField()
    base_url = models.TextField(null=True)
    custom_models = ArrayField(models.TextField(), default=list, db_default=[])
    with_default_models = models.BooleanField(default=True, db_default=True)
    extra_headers = models.TextField(null=True)
    extra_header_keys = ArrayField(models.TextField(), default=list, db_default=[])
    config = models.JSONField(null=True)
    external_id = models.TextField(null=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="llm_api_keys", null=True, db_index=False)
    organization = models.ForeignKey("Organization", on_delete=models.CASCADE, related_name="organization_llm_api_keys", null=True, db_index=False)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "llm_api_keys"
        constraints = [
            models.UniqueConstraint(fields=["project", "provider"], name="llm_api_keys_project_id_provider_key"),
            models.UniqueConstraint(fields=["organization", "provider"], name="llm_api_keys_organization_id_provider_key"),
        ]


class OrganizationMembership(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    organization = models.ForeignKey("Organization", on_delete=models.CASCADE, related_name="organization_memberships", db_column="org_id", db_index=False)
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="organization_memberships", db_index=False)
    role = models.TextField(choices=Role.choices)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "organization_memberships"
        constraints = [
            models.UniqueConstraint(fields=["organization", "user"], name="organization_memberships_org_id_user_id_key"),
        ]
        indexes = [
            models.Index(fields=["user"]),
        ]


class Group(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    organization = models.ForeignKey("Organization", on_delete=models.CASCADE, related_name="groups", db_column="org_id", db_index=False)
    display_name = models.TextField()
    external_id = models.TextField(null=True)
    source = models.TextField(choices=GroupSource.choices)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "groups"
        indexes = [
            models.Index(fields=["organization", "display_name"]),
        ]


class GroupMembership(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    group = models.ForeignKey("Group", on_delete=models.CASCADE, related_name="members", db_index=False)
    organization_membership = models.ForeignKey("OrganizationMembership", on_delete=models.CASCADE, related_name="group_memberships", db_column="org_membership_id", db_index=False)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))

    class Meta:
        db_table = "group_memberships"
        constraints = [
            models.UniqueConstraint(fields=["group", "organization_membership"], name="group_memberships_group_id_org_membership_id_key"),
        ]
        indexes = [
            models.Index(fields=["organization_membership"]),
        ]


class ProjectMembership(models.Model):
    pk = models.CompositePrimaryKey("project_id", "user_id")
    organization_membership = models.ForeignKey("OrganizationMembership", on_delete=models.CASCADE, related_name="project_memberships", db_column="org_membership_id", db_index=False)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="project_members", db_index=False)
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="project_memberships", db_index=False)
    role = models.TextField(choices=Role.choices)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "project_memberships"
        indexes = [
            models.Index(fields=["user"]),
            models.Index(fields=["project"]),
            models.Index(fields=["organization_membership"]),
        ]


class MembershipInvitation(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    email = models.TextField()
    organization = models.ForeignKey("Organization", on_delete=models.CASCADE, related_name="membership_invitation", db_column="org_id", db_index=False)
    org_role = models.TextField(choices=Role.choices)
    project = models.ForeignKey("Project", on_delete=models.SET_NULL, related_name="invitations", null=True, db_index=False)
    project_role = models.TextField(choices=Role.choices, null=True)
    invited_by_user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="invitations", null=True, db_index=False)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "membership_invitations"
        constraints = [
            models.UniqueConstraint(fields=["email", "organization"], name="membership_invitations_email_org_id_key"),
        ]
        indexes = [
            models.Index(fields=["project"]),
            models.Index(fields=["organization"]),
            models.Index(fields=["email"]),
        ]


class TraceSession(models.Model):
    pk = models.CompositePrimaryKey("id", "project_id")
    id = models.TextField(default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="sessions", db_index=False)
    bookmarked = models.BooleanField(default=False, db_default=False)
    public = models.BooleanField(default=False, db_default=False)
    environment = models.TextField(default="default", db_default="default")
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "trace_sessions"
        indexes = [
            models.Index(fields=["project", "-created_at"]),
        ]


class ScoreConfig(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="score_config", db_index=False)
    name = models.TextField()
    data_type = models.TextField(choices=ScoreConfigDataType.choices)
    is_archived = models.BooleanField(default=False, db_default=False)
    min_value = models.FloatField(null=True)
    max_value = models.FloatField(null=True)
    categories = models.JSONField(null=True)
    description = models.TextField(null=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "score_configs"
        constraints = [
            models.UniqueConstraint(fields=["id", "project"], name="score_configs_id_project_id_key"),
        ]
        indexes = [
            models.Index(fields=["data_type"]),
            models.Index(fields=["is_archived"]),
            models.Index(fields=["project"]),
            models.Index(fields=["categories"]),
            models.Index(fields=["created_at"]),
            models.Index(fields=["updated_at"]),
        ]


class AnnotationQueue(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    name = models.TextField()
    description = models.TextField(null=True)
    score_config_ids = ArrayField(models.TextField(), default=list, db_default=[])
    session_view_id = models.TextField(null=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="annotation_queue", db_index=False)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "annotation_queues"
        constraints = [
            models.UniqueConstraint(fields=["project", "name"], name="annotation_queues_project_id_name_key"),
        ]
        indexes = [
            models.Index(fields=["id", "project"]),
            models.Index(fields=["project", "created_at"]),
            models.Index(fields=["project", "session_view_id"]),
        ]


class AnnotationQueueItem(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    queue = models.ForeignKey("AnnotationQueue", on_delete=models.CASCADE, related_name="annotation_queue_item", db_index=False)
    object_id = models.TextField()
    object_type = models.TextField(choices=AnnotationQueueObjectType.choices)
    status = models.TextField(choices=AnnotationQueueStatus.choices, default=AnnotationQueueStatus.PENDING, db_default=AnnotationQueueStatus.PENDING)
    locked_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    locked_by_user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="annotated_locked_item", null=True, db_index=False)
    annotator_user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="annotated_completed_item", null=True, db_index=False)
    completed_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="annotation_queue_item", db_index=False)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "annotation_queue_items"
        indexes = [
            models.Index(fields=["project", "queue", "status"]),
            models.Index(fields=["project", "queue", "created_at", "id"]),
            models.Index(fields=["object_id", "object_type", "project", "queue"]),
            models.Index(fields=["annotator_user"]),
            models.Index(fields=["created_at"]),
        ]


class AnnotationQueueAssignment(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="annotation_queue_assignment", db_index=False)
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="annotation_queue_assignment", db_index=False)
    queue = models.ForeignKey("AnnotationQueue", on_delete=models.CASCADE, related_name="annotation_queue_assignment", db_index=False)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "annotation_queue_assignments"
        constraints = [
            models.UniqueConstraint(fields=["project", "queue", "user"], name="annotation_queue_assignments_project_id_queue_id_user_id_key"),
        ]


class CronJobs(models.Model):
    name = models.TextField(primary_key=True, default=None)
    last_run = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    job_started_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    state = models.TextField(null=True)

    class Meta:
        db_table = "cron_jobs"


class Dataset(models.Model):
    pk = models.CompositePrimaryKey("id", "project_id")
    id = models.TextField(default=cuid_str)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="dataset", db_index=False)
    name = models.TextField()
    description = models.TextField(null=True)
    metadata = models.JSONField(null=True)
    remote_experiment_url = models.TextField(null=True)
    remote_experiment_payload = models.JSONField(null=True)
    remote_experiment_enabled = models.BooleanField(default=True, db_default=True)
    remote_experiment_secret_key = models.TextField(null=True)
    remote_experiment_display_secret_key = models.TextField(null=True)
    remote_experiment_request_headers = models.JSONField(null=True)
    remote_experiment_display_headers = models.JSONField(null=True)
    input_schema = PlainJSONField(null=True)
    expected_output_schema = PlainJSONField(null=True)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "datasets"
        constraints = [
            models.UniqueConstraint(fields=["project", "name"], name="datasets_project_id_name_key"),
        ]
        indexes = [
            models.Index(fields=["created_at"]),
            models.Index(fields=["updated_at"]),
        ]


class DatasetItem(models.Model):
    pk = models.CompositePrimaryKey("id", "project_id", "valid_from")
    id = models.TextField(default=cuid_str)
    project_id = models.TextField()
    status = models.TextField(choices=DatasetStatus.choices, null=True, default=DatasetStatus.ACTIVE, db_default=DatasetStatus.ACTIVE)
    input = models.JSONField(null=True)
    expected_output = models.JSONField(null=True)
    metadata = models.JSONField(null=True)
    source_trace_id = models.TextField(null=True)
    source_observation_id = models.TextField(null=True)
    dataset_id = models.TextField()
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    valid_from = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    valid_to = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    is_deleted = models.BooleanField(default=False, db_default=False)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "dataset_items"
        indexes = [
            models.Index(fields=["project_id", "valid_to"]),
            models.Index(fields=["project_id", "id", "valid_from"]),
            HashIndex(fields=["source_trace_id"]),
            HashIndex(fields=["source_observation_id"]),
            HashIndex(fields=["dataset_id"]),
            models.Index(fields=["created_at"]),
            models.Index(fields=["updated_at"]),
        ]


class DatasetRuns(models.Model):
    pk = models.CompositePrimaryKey("id", "project_id")
    id = models.TextField(default=cuid_str)
    project_id = models.TextField()
    name = models.TextField()
    description = models.TextField(null=True)
    metadata = models.JSONField(null=True)
    dataset_id = models.TextField()
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "dataset_runs"
        constraints = [
            models.UniqueConstraint(fields=["dataset_id", "project_id", "name"], name="dataset_runs_dataset_id_project_id_name_key"),
        ]
        indexes = [
            HashIndex(fields=["dataset_id"]),
            models.Index(fields=["created_at"]),
            models.Index(fields=["updated_at"]),
        ]


class Comment(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="comment", db_index=False)
    object_type = models.TextField(choices=CommentObjectType.choices)
    object_id = models.TextField()
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    content = models.TextField()
    author_user_id = models.TextField(null=True)
    data_field = models.TextField(null=True)
    path = ArrayField(models.TextField(), default=list, db_default=[])
    range_start = ArrayField(models.IntegerField(), default=list, db_default=[])
    range_end = ArrayField(models.IntegerField(), default=list, db_default=[])
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "comments"
        indexes = [
            models.Index(fields=["project", "object_type", "object_id"]),
        ]


class CommentReaction(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="comment_reactions", db_index=False)
    comment = models.ForeignKey("Comment", on_delete=models.CASCADE, related_name="reactions", db_index=False)
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="comment_reactions", db_index=False)
    emoji = models.TextField()
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))

    class Meta:
        db_table = "comment_reactions"
        constraints = [
            models.UniqueConstraint(fields=["comment", "user", "emoji"], name="comment_reactions_comment_id_user_id_emoji_key"),
        ]


class NotificationPreference(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="notification_preferences", db_index=False)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="notification_preference", db_index=False)
    channel = models.TextField(choices=NotificationChannel.choices)
    type = models.TextField(choices=NotificationType.choices)
    enabled = models.BooleanField(default=True, db_default=True)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "notification_preferences"
        constraints = [
            models.UniqueConstraint(fields=["user", "project", "channel", "type"], name="notification_preferences_user_id_project_id_channel_type_key"),
        ]


class Prompt(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="prompt", db_index=False)
    created_by = models.TextField()
    prompt = models.JSONField()
    name = models.TextField()
    version = models.IntegerField()
    type = models.TextField(default="text", db_default="text")
    is_active = models.BooleanField(null=True)
    config = PlainJSONField(default=dict)
    tags = ArrayField(models.TextField(), default=list, db_default=[])
    labels = ArrayField(models.TextField(), default=list, db_default=[])
    commit_message = models.TextField(null=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "prompts"
        constraints = [
            models.UniqueConstraint(fields=["project", "name", "version"], name="prompts_project_id_name_version_key"),
        ]
        indexes = [
            models.Index(fields=["project", "id"]),
            models.Index(fields=["created_at"]),
            models.Index(fields=["updated_at"]),
            GinIndex(fields=["tags"], name="prompts_tags_idx", opclasses=["array_ops"]),
        ]


class PromptDependency(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="prompt_dependency", db_index=False)
    parent = models.ForeignKey("Prompt", on_delete=models.CASCADE, related_name="prompt_dependency", db_index=False)
    child_name = models.TextField()
    child_label = models.TextField(null=True)
    child_version = models.IntegerField(null=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "prompt_dependencies"
        indexes = [
            models.Index(fields=["project", "parent"]),
            models.Index(fields=["project", "child_name"]),
        ]


class PromptProtectedLabels(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="prompt_protected_labels", db_index=False)
    label = models.TextField()
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "prompt_protected_labels"
        constraints = [
            models.UniqueConstraint(fields=["project", "label"], name="prompt_protected_labels_project_id_label_key"),
        ]


class Skill(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="skill", db_index=False)
    created_by = models.TextField()
    name = models.TextField()
    description = models.TextField()
    frontmatter = models.JSONField(default=dict)
    version = models.IntegerField()
    tags = ArrayField(models.TextField(), default=list, db_default=[])
    labels = ArrayField(models.TextField(), default=list, db_default=[])
    commit_message = models.TextField(null=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "skills"
        constraints = [
            models.UniqueConstraint(fields=["project", "name", "version"], name="skills_project_id_name_version_key"),
        ]
        indexes = [
            models.Index(fields=["created_at"]),
            models.Index(fields=["updated_at"]),
            GinIndex(fields=["tags"], name="skills_tags_idx", opclasses=["array_ops"]),
            GinIndex(fields=["labels"], name="skills_labels_idx", opclasses=["array_ops"]),
        ]


class SkillFile(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="skill_file", db_index=False)
    skill = models.ForeignKey("Skill", on_delete=models.CASCADE, related_name="files", db_index=False)
    blob = models.ForeignKey("SkillBlob", on_delete=models.RESTRICT, related_name="files", db_index=False)
    path = models.TextField()

    class Meta:
        db_table = "skill_files"
        constraints = [
            models.UniqueConstraint(fields=["project", "skill", "path"], name="skill_files_project_id_skill_id_path_key"),
        ]
        indexes = [
            models.Index(fields=["project", "blob"]),
        ]


class SkillBlob(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="skill_blob", db_index=False)
    sha256_hash = NativeCharField(max_length=44, db_column_type="char(44)", db_column="sha_256_hash")
    content_type = models.TextField()
    content_length = models.IntegerField()
    content = models.TextField()

    class Meta:
        db_table = "skill_blobs"
        constraints = [
            models.UniqueConstraint(fields=["project", "sha256_hash"], name="skill_blobs_project_id_sha_256_hash_key"),
        ]


class Model(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    scope = models.TextField(choices=ModelScope.choices)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="model", null=True, db_index=False)
    organization = models.ForeignKey("Organization", on_delete=models.CASCADE, related_name="models", null=True, db_index=False)
    model_name = models.TextField()
    match_pattern = models.TextField()
    start_date = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    input_price = models.DecimalField(max_digits=65, decimal_places=30, null=True)
    output_price = models.DecimalField(max_digits=65, decimal_places=30, null=True)
    total_price = models.DecimalField(max_digits=65, decimal_places=30, null=True)
    unit = models.TextField(null=True)
    tokenizer_id = models.TextField(null=True)
    tokenizer_config = models.JSONField(null=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "models"
        constraints = [
            models.UniqueConstraint(fields=["project", "model_name", "start_date", "unit"], name="models_project_id_model_name_start_date_unit_key"),
        ]
        indexes = [
            models.Index(fields=["model_name"]),
            models.Index(fields=["scope"]),
        ]


class Price(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    model = models.ForeignKey("Model", on_delete=models.CASCADE, related_name="price", db_index=False)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="price", null=True, db_index=False)
    pricing_tier = models.ForeignKey("PricingTier", on_delete=models.CASCADE, related_name="prices", db_index=False)
    usage_type = models.TextField()
    price = models.DecimalField(max_digits=65, decimal_places=30)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "prices"
        constraints = [
            models.UniqueConstraint(fields=["model", "usage_type", "pricing_tier"], name="prices_model_id_usage_type_pricing_tier_id_key"),
        ]
        indexes = [
            models.Index(fields=["pricing_tier"]),
        ]


class PricingTier(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    model = models.ForeignKey("Model", on_delete=models.CASCADE, related_name="pricing_tiers", db_index=False)
    name = models.TextField()
    is_default = models.BooleanField(default=False, db_default=False)
    priority = models.IntegerField()
    conditions = models.JSONField()
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "pricing_tiers"
        constraints = [
            models.UniqueConstraint(fields=["model", "priority"], name="pricing_tiers_model_id_priority_key"),
            models.UniqueConstraint(fields=["model", "name"], name="pricing_tiers_model_id_name_key"),
        ]


class AuditLog(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    type = models.TextField(choices=AuditLogRecordType.choices, default=AuditLogRecordType.USER, db_default=AuditLogRecordType.USER)
    api_key_id = models.TextField(null=True)
    user_id = models.TextField(null=True)
    org_id = models.TextField()
    user_org_role = models.TextField(null=True)
    project_id = models.TextField(null=True)
    user_project_role = models.TextField(null=True)
    resource_type = models.TextField()
    resource_id = models.TextField()
    action = models.TextField()
    before = models.TextField(null=True)
    after = models.TextField(null=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "audit_logs"
        indexes = [
            models.Index(fields=["project_id"]),
            models.Index(fields=["api_key_id"]),
            models.Index(fields=["user_id"]),
            models.Index(fields=["org_id"]),
            models.Index(fields=["created_at"]),
            models.Index(fields=["updated_at"]),
        ]


class AuditLogStaging(models.Model):
    id = models.UUIDField(primary_key=True)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    payload = models.JSONField()
    failed_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    last_error = models.TextField(null=True)

    class Meta:
        db_table = "audit_log_staging"


class EvalTemplate(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="eval_template", null=True, db_index=False)
    name = models.TextField()
    version = models.IntegerField()
    prompt = models.TextField(null=True)
    type = models.TextField(choices=EvalTemplateType.choices, default=EvalTemplateType.LLM_AS_JUDGE, db_default=EvalTemplateType.LLM_AS_JUDGE)
    partner = models.TextField(null=True)
    model = models.TextField(null=True)
    provider = models.TextField(null=True)
    model_params = models.JSONField(null=True)
    vars = ArrayField(models.TextField(), default=list, db_default=[])
    output_definition = models.JSONField(null=True, db_column="output_schema")
    source_code = models.CharField(max_length=262144, null=True)
    source_code_language = models.TextField(choices=EvalTemplateSourceCodeLanguage.choices, null=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "eval_templates"
        constraints = [
            models.UniqueConstraint(fields=["project", "name", "version"], name="eval_templates_project_id_name_version_key"),
        ]
        indexes = [
            models.Index(fields=["project", "id"]),
        ]


class Evaluator(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="evaluator", db_index=False)
    name = models.TextField()
    type = models.TextField(choices=EvalTemplateType.choices)
    is_built_in = models.BooleanField(default=False, db_default=False)
    description = models.TextField(null=True)
    created_by_user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="evaluators_created", null=True, db_index=False)
    blocked_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    block_reason = models.TextField(choices=EvaluatorBlockReason.choices, null=True)
    block_message = models.TextField(null=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "evaluators"
        indexes = [
            models.Index(fields=["project", "-created_at"]),
        ]


class FacetEvaluatorOutputConfig(models.Model):
    evaluator = models.OneToOneField("Evaluator", on_delete=models.CASCADE, related_name="facet_output_config", primary_key=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="facet_evaluator_output_configs", db_index=False)
    clustering = models.JSONField(default=dict)
    display = models.JSONField(default=dict)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "facet_evaluator_output_configs"
        indexes = [
            models.Index(fields=["project"]),
        ]


class EvaluatorVersion(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    evaluator = models.ForeignKey("Evaluator", on_delete=models.CASCADE, related_name="versions", db_index=False)
    version = models.IntegerField()
    created_by_user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="evaluator_versions_created", null=True, db_index=False)
    prompt = models.TextField(null=True)
    prompt_messages = models.JSONField(null=True)
    partner = models.TextField(null=True)
    model = models.TextField(null=True)
    provider = models.TextField(null=True)
    model_params = models.JSONField(null=True)
    vars = ArrayField(models.TextField(), default=list, db_default=[])
    variable_mapping = models.JSONField(null=True)
    output_definition = models.JSONField(null=True)
    source_code = models.CharField(max_length=262144, null=True)
    source_code_language = models.TextField(choices=EvaluatorSourceCodeLanguage.choices, null=True)
    questions = models.JSONField(null=True)

    class Meta:
        db_table = "evaluator_versions"
        constraints = [
            models.UniqueConstraint(fields=["evaluator", "version"], name="evaluator_versions_evaluator_id_version_key"),
        ]


class JobConfiguration(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="job_configuration", db_index=False)
    job_type = models.TextField(choices=JobType.choices)
    status = models.TextField(choices=JobConfigState.choices, default=JobConfigState.ACTIVE, db_default=JobConfigState.ACTIVE)
    blocked_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    block_reason = models.TextField(choices=EvaluatorBlockReason.choices, null=True)
    block_message = models.TextField(null=True)
    eval_template = models.ForeignKey("EvalTemplate", on_delete=models.SET_NULL, related_name="job_configuration", null=True, db_index=False)
    score_name = models.TextField()
    filter = models.JSONField()
    target_object = models.TextField()
    variable_mapping = models.JSONField()
    sampling = models.DecimalField(max_digits=65, decimal_places=30)
    delay = models.IntegerField()
    time_scope = ArrayField(models.TextField(), default=job_configuration_time_scope_default)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "job_configurations"
        indexes = [
            models.Index(fields=["project", "id"]),
        ]


class EvaluationRule(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="evaluation_rule", db_index=False)
    created_by_user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="evaluation_rules_created", null=True, db_index=False)
    name = models.TextField()
    status = models.TextField(choices=JobConfigState.choices, default=JobConfigState.ACTIVE, db_default=JobConfigState.ACTIVE)
    target_object = models.TextField()
    filter = models.JSONField()
    sampling = models.DecimalField(max_digits=65, decimal_places=30)
    delay = models.IntegerField()
    idle_time = models.IntegerField(null=True)
    time_scope = ArrayField(models.TextField(), default=evaluation_rule_time_scope_default)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "evaluation_rules"
        indexes = [
            models.Index(fields=["project", "-updated_at"]),
        ]


class TracingReadinessSettings(models.Model):
    project = models.OneToOneField("Project", on_delete=models.CASCADE, related_name="tracing_readiness_settings", primary_key=True)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    created_by_user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="tracing_readiness_created", db_column="created_by", null=True, db_index=False)
    updated_by_user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="tracing_readiness_updated", db_column="updated_by", null=True, db_index=False)
    trace_idle_ms = models.IntegerField(null=True)
    session_idle_ms = models.IntegerField(null=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "tracing_readiness_settings"


class EvaluationRuleEvaluatorAssignment(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="evaluation_rule_evaluator_assignment", db_index=False)
    evaluation_rule = models.ForeignKey("EvaluationRule", on_delete=models.CASCADE, related_name="assignments", db_index=False)
    evaluator = models.ForeignKey("Evaluator", on_delete=models.CASCADE, related_name="assignments", db_index=False)
    variable_mapping = models.JSONField(null=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "evaluation_rule_evaluator_assignments"
        constraints = [
            models.UniqueConstraint(fields=["evaluation_rule", "evaluator"], name="evaluation_rule_assignments_rule_evaluator_key"),
        ]
        indexes = [
            models.Index(fields=["project"]),
            models.Index(fields=["evaluator"]),
        ]


class JobExecution(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="job_execution", db_index=False)
    job_configuration_id = models.TextField()
    job_template_id = models.TextField(null=True)
    status = models.TextField(choices=JobExecutionStatus.choices)
    start_time = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    end_time = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    error = models.TextField(null=True)
    job_input_trace_id = models.TextField(null=True)
    job_input_trace_timestamp = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    job_input_observation_id = models.TextField(null=True)
    job_input_dataset_item_id = models.TextField(null=True)
    job_input_dataset_item_valid_from = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    job_output_score_id = models.TextField(null=True)
    execution_trace_id = models.TextField(null=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "job_executions"
        indexes = [
            models.Index(fields=["project", "job_configuration_id", "job_input_trace_id"]),
            models.Index(fields=["project", "job_output_score_id"]),
            models.Index(fields=["job_configuration_id"]),
        ]


class DefaultLlmModel(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="default_llm_model", db_index=False)
    llm_api_key = models.ForeignKey("LlmApiKeys", on_delete=models.CASCADE, related_name="default_llm_model", db_index=False)
    provider = models.TextField()
    adapter = models.TextField()
    model = models.TextField()
    model_params = models.JSONField(null=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "default_llm_models"
        constraints = [
            models.UniqueConstraint(fields=["project"], name="default_llm_models_project_id_key"),
        ]


class TopicConfig(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    created_by_user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="topic_configs_created", db_column="created_by", null=True, db_index=False)
    updated_by_user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="topic_configs_updated", db_column="updated_by", null=True, db_index=False)
    project = models.OneToOneField("Project", on_delete=models.CASCADE, related_name="topic_config", null=True)
    organization = models.OneToOneField("Organization", on_delete=models.CASCADE, related_name="topic_config", null=True)
    max_sampling_rate = models.FloatField(null=True)
    enabled = models.BooleanField(default=False, db_default=False)
    blocked_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    block_reason = models.TextField(choices=EvaluatorBlockReason.choices, null=True)
    block_message = models.TextField(null=True)
    summary_llm_api_key = models.ForeignKey("LlmApiKeys", on_delete=models.SET_NULL, related_name="topic_summary_configs", null=True, db_index=False)
    summary_model = models.TextField(null=True)
    summary_model_params = models.JSONField(null=True)
    embedding_llm_api_key = models.ForeignKey("LlmApiKeys", on_delete=models.SET_NULL, related_name="topic_embedding_configs", null=True, db_index=False)
    embedding_model = models.TextField(null=True)
    embedding_dimensions = models.IntegerField(default=1024, db_default=1024)
    clustering_llm_api_key = models.ForeignKey("LlmApiKeys", on_delete=models.SET_NULL, related_name="topic_clustering_configs", null=True, db_index=False)
    clustering_model = models.TextField(null=True)
    clustering_model_params = models.JSONField(null=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "topic_configs"
        indexes = [
            models.Index(fields=["summary_llm_api_key"]),
            models.Index(fields=["embedding_llm_api_key"]),
            models.Index(fields=["clustering_llm_api_key"]),
        ]


class SsoConfig(models.Model):
    domain = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    auth_provider = models.TextField()
    auth_config = models.JSONField(null=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "sso_configs"


class VerifiedDomain(models.Model):
    id = models.TextField(primary_key=True, default=uuid4_str)
    organization = models.ForeignKey("Organization", on_delete=models.CASCADE, related_name="verified_domains", db_index=False)
    domain = models.TextField()
    verification_token = models.TextField(unique=True, default=uuid4_str)
    verified_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    created_by_user_id = models.TextField(null=True)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "verified_domains"
        constraints = [
            models.UniqueConstraint(fields=["organization", "domain"], name="verified_domains_organization_id_domain_key"),
        ]
        indexes = [
            models.Index(fields=["organization"]),
        ]


class PosthogIntegration(models.Model):
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="posthog_integration", primary_key=True, db_index=False)
    encrypted_posthog_api_key = models.TextField()
    posthog_host_name = models.TextField()
    last_sync_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    enabled = models.BooleanField()
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    export_source = models.TextField(choices=AnalyticsIntegrationExportSource.choices, default=AnalyticsIntegrationExportSource.TRACES_OBSERVATIONS, db_default=AnalyticsIntegrationExportSource.TRACES_OBSERVATIONS)
    backfill = models.BooleanField(default=True, db_default=True)
    last_error = models.TextField(null=True)
    last_error_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)

    class Meta:
        db_table = "posthog_integrations"


class MixpanelIntegration(models.Model):
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="mixpanel_integration", primary_key=True, db_index=False)
    encrypted_mixpanel_project_token = models.TextField()
    mixpanel_region = models.TextField()
    last_sync_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    enabled = models.BooleanField()
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    export_source = models.TextField(choices=AnalyticsIntegrationExportSource.choices, default=AnalyticsIntegrationExportSource.TRACES_OBSERVATIONS, db_default=AnalyticsIntegrationExportSource.TRACES_OBSERVATIONS)
    backfill = models.BooleanField(default=True, db_default=True)
    last_error = models.TextField(null=True)
    last_error_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)

    class Meta:
        db_table = "mixpanel_integrations"


class BlobStorageIntegration(models.Model):
    id = models.TextField(primary_key=True, db_default=RawSQL("(gen_random_uuid())::text", []))
    scope = models.TextField(choices=BlobStorageIntegrationScope.choices, default=BlobStorageIntegrationScope.PROJECT, db_default=BlobStorageIntegrationScope.PROJECT)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="blob_storage_integration", null=True, db_index=False)
    org = models.OneToOneField("Organization", on_delete=models.CASCADE, related_name="blob_storage_integration", null=True)
    type = models.TextField(choices=BlobStorageIntegrationType.choices)
    bucket_name = models.TextField()
    prefix = models.TextField()
    auth_type = models.TextField(choices=StorageIntegrationAuthType.choices, default=StorageIntegrationAuthType.ACCESS_KEYS, db_default=StorageIntegrationAuthType.ACCESS_KEYS)
    access_key_id = models.TextField(null=True)
    secret_access_key = models.TextField(null=True)
    role_arn = models.TextField(null=True)
    external_id = models.TextField(null=True)
    region = models.TextField()
    endpoint = models.TextField(null=True)
    force_path_style = models.BooleanField()
    next_sync_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    last_sync_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    enabled = models.BooleanField()
    export_frequency = models.TextField()
    file_type = models.TextField(choices=BlobStorageIntegrationFileType.choices, default=BlobStorageIntegrationFileType.CSV, db_default=BlobStorageIntegrationFileType.CSV)
    export_mode = models.TextField(choices=BlobStorageExportMode.choices, default=BlobStorageExportMode.FULL_HISTORY, db_default=BlobStorageExportMode.FULL_HISTORY)
    export_start_date = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    export_source = models.TextField(choices=AnalyticsIntegrationExportSource.choices, null=True)
    export_field_groups = ArrayField(models.TextField(), default=blob_storage_integration_export_field_groups_default)
    compressed = models.BooleanField(default=True, db_default=True)
    export_tuning = models.JSONField(null=True)
    run_started_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    backfill = models.BooleanField(default=True, db_default=True)
    last_error = models.TextField(null=True)
    last_error_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    last_failure_notification_sent_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "blob_storage_integrations"


class ExternalMediaStorageIntegration(models.Model):
    project = models.OneToOneField("Project", on_delete=models.CASCADE, related_name="external_media_storage_integration", primary_key=True)
    type = models.TextField(choices=ExternalMediaStorageIntegrationType.choices)
    bucket_name = models.TextField()
    prefix = models.TextField(null=True)
    auth_type = models.TextField(choices=StorageIntegrationAuthType.choices, default=StorageIntegrationAuthType.ACCESS_KEYS, db_default=StorageIntegrationAuthType.ACCESS_KEYS)
    access_key_id = models.TextField(null=True)
    secret_access_key = models.TextField(null=True)
    role_arn = models.TextField(null=True)
    external_id = models.TextField(null=True)
    region = models.TextField()
    endpoint = models.TextField(null=True)
    force_path_style = models.BooleanField()
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "external_media_storage_integrations"


class WebCalloutEndpoint(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="web_callout_endpoints", db_index=False)
    name = models.TextField(default="Default", db_default="Default")
    url = models.TextField()
    enabled = models.BooleanField(default=True, db_default=True)
    toast_message = models.TextField(default="Callout sent", db_default="Callout sent")
    request_headers = models.TextField(null=True)
    request_header_keys = ArrayField(models.TextField(), default=list, db_default=[])
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "web_callout_endpoints"
        indexes = [
            models.Index(fields=["project"]),
            models.Index(fields=["project", "enabled"]),
        ]


class BatchExport(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="batch_export", db_index=False)
    user_id = models.TextField()
    finished_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    expires_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    name = models.TextField()
    status = models.TextField()
    query = models.JSONField()
    format = models.TextField()
    url = models.TextField(null=True)
    log = models.TextField(null=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "batch_exports"
        indexes = [
            models.Index(fields=["project", "user_id"]),
            models.Index(fields=["status"]),
        ]


class BatchAction(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="batch_action", db_index=False)
    user_id = models.TextField()
    action_type = models.TextField()
    table_name = models.TextField()
    status = models.TextField()
    finished_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    query = models.JSONField()
    config = models.JSONField(null=True)
    total_count = models.IntegerField(null=True)
    processed_count = models.IntegerField(null=True)
    failed_count = models.IntegerField(null=True)
    log = models.TextField(null=True)
    cursor = models.JSONField(null=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "batch_actions"
        indexes = [
            models.Index(fields=["project", "user_id"]),
            models.Index(fields=["status"]),
            models.Index(fields=["project", "action_type"]),
        ]


class Media(models.Model):
    pk = models.CompositePrimaryKey("project_id", "id")
    id = models.TextField()
    sha256_hash = NativeCharField(max_length=44, db_column_type="char(44)", db_column="sha_256_hash")
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="media", db_index=False)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    uploaded_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    upload_http_status = models.IntegerField(null=True)
    upload_http_error = models.TextField(null=True)
    bucket_path = models.TextField()
    bucket_name = models.TextField()
    content_type = models.TextField()
    content_length = models.BigIntegerField()
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "media"
        constraints = [
            models.UniqueConstraint(fields=["project", "id"], name="media_project_id_id_key"),
            models.UniqueConstraint(fields=["project", "sha256_hash"], name="media_project_id_sha_256_hash_key"),
        ]
        indexes = [
            models.Index(fields=["project", "created_at"]),
        ]


class TraceMedia(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    project_id = models.TextField()
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    media_id = models.TextField()
    trace_id = models.TextField()
    field = models.TextField()
    origin = models.TextField(choices=MediaAssociationOrigin.choices, default=MediaAssociationOrigin.UNKNOWN, db_default=MediaAssociationOrigin.UNKNOWN)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "trace_media"
        constraints = [
            models.UniqueConstraint(fields=["project_id", "trace_id", "media_id", "field"], name="trace_media_project_id_trace_id_media_id_field_key"),
        ]
        indexes = [
            models.Index(fields=["project_id", "media_id"]),
        ]


class ObservationMedia(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    project_id = models.TextField()
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    media_id = models.TextField()
    trace_id = models.TextField()
    observation_id = models.TextField()
    field = models.TextField()
    origin = models.TextField(choices=MediaAssociationOrigin.choices, default=MediaAssociationOrigin.UNKNOWN, db_default=MediaAssociationOrigin.UNKNOWN)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "observation_media"
        constraints = [
            models.UniqueConstraint(fields=["project_id", "trace_id", "observation_id", "media_id", "field"], name="observation_media_project_id_trace_id_observation_id_media_id_field_key"),
        ]
        indexes = [
            models.Index(fields=["project_id", "media_id"]),
        ]


class DatasetItemMedia(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    project_id = models.TextField()
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    media_id = models.TextField()
    dataset_id = models.TextField()
    dataset_item_id = models.TextField()
    dataset_item_valid_from = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    field = models.TextField()
    json_path = models.TextField(null=True)
    reference_string = models.TextField(null=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "dataset_item_media"
        constraints = [
            models.UniqueConstraint(fields=["project_id", "dataset_item_id", "dataset_item_valid_from", "field", "json_path"], name="dataset_item_media_item_version_field_path_key"),
        ]
        indexes = [
            models.Index(fields=["project_id", "media_id"]),
            models.Index(fields=["project_id", "dataset_id"]),
        ]


class BillingMeterBackup(models.Model):
    pk = models.CompositePrimaryKey("stripe_customer_id", "meter_id", "start_time", "end_time")
    stripe_customer_id = models.TextField()
    meter_id = models.TextField()
    start_time = UtcDateTimeField(db_column_type="timestamp(3)")
    end_time = UtcDateTimeField(db_column_type="timestamp(3)")
    aggregated_value = models.IntegerField()
    event_name = models.TextField()
    org_id = models.TextField()
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "billing_meter_backups"
        constraints = [
            models.UniqueConstraint(fields=["stripe_customer_id", "meter_id", "start_time", "end_time"], name="billing_meter_backups_stripe_customer_id_meter_id_start_time_end_time_key"),
        ]
        indexes = [
            models.Index(fields=["stripe_customer_id", "meter_id", "start_time", "end_time"]),
        ]


class LlmSchema(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="llm_schema", db_index=False)
    name = models.TextField()
    description = models.TextField()
    schema = PlainJSONField()
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "llm_schemas"
        constraints = [
            models.UniqueConstraint(fields=["project", "name"], name="llm_schemas_project_id_name_key"),
        ]


class LlmTool(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="llm_tool", db_index=False)
    name = models.TextField()
    description = models.TextField()
    parameters = PlainJSONField()
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "llm_tools"
        constraints = [
            models.UniqueConstraint(fields=["project", "name"], name="llm_tools_project_id_name_key"),
        ]


class Dashboard(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    created_by_user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="dashboard_created", db_column="created_by", null=True, db_index=False)
    updated_by_user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="dashboard_updated", db_column="updated_by", null=True, db_index=False)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="dashboard", null=True, db_index=False)
    name = models.TextField()
    description = models.TextField()
    definition = models.JSONField()
    filters = models.JSONField(default=list)
    default_date_range = models.TextField(null=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "dashboards"


class DashboardWidget(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    created_by_user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="dashboard_widgets_created", db_column="created_by", null=True, db_index=False)
    updated_by_user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="dashboard_widgets_updated", db_column="updated_by", null=True, db_index=False)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="dashboard_widget", null=True, db_index=False)
    name = models.TextField()
    description = models.TextField()
    view = models.TextField(choices=DashboardWidgetViews.choices)
    dimensions = models.JSONField()
    metrics = models.JSONField()
    filters = models.JSONField()
    chart_type = models.TextField(choices=DashboardWidgetChartType.choices)
    chart_config = models.JSONField()
    min_version = models.IntegerField(default=1, db_default=1)
    definition = models.JSONField(null=True)
    revision = models.IntegerField(default=0, db_default=0)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "dashboard_widgets"


class TableViewPreset(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="table_view_preset", db_index=False)
    name = models.TextField()
    table_name = models.TextField()
    created_by_user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="table_view_preset_created", db_column="created_by", null=True, db_index=False)
    updated_by_user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="table_view_preset_updated", db_column="updated_by", null=True, db_index=False)
    filters = models.JSONField()
    column_order = models.JSONField()
    column_visibility = models.JSONField()
    search_query = models.TextField(null=True)
    order_by = models.JSONField(null=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "table_view_presets"
        constraints = [
            models.UniqueConstraint(fields=["project", "table_name", "name"], name="table_view_presets_project_id_table_name_name_key"),
        ]


class SessionView(models.Model):
    ownership = models.TextField(choices=SessionViewOwnership.choices, default=SessionViewOwnership.PROJECT, db_default=SessionViewOwnership.PROJECT)
    is_pinned_by_default_for_project = models.BooleanField(default=False, db_default=False)
    id = models.TextField(primary_key=True, default=cuid_str)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="session_views", db_index=False)
    name = models.TextField()
    filters = models.JSONField()
    view_mode = models.TextField(choices=SessionViewMode.choices)
    unmatched_traces = models.TextField(choices=SessionUnmatchedTraces.choices)
    created_by_user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="session_views_created", db_column="created_by", null=True, db_index=False)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "session_views"
        constraints = [
            models.UniqueConstraint(fields=["project", "id"], name="session_views_project_id_id_key"),
        ]


class SessionViewPinOverride(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="session_view_pin_overrides", db_index=False)
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="session_view_pin_overrides", db_index=False)
    view_id = models.TextField(null=True)
    """Null identifies the built-in Messages view."""
    is_pinned = models.BooleanField(default=True, db_default=True)
    position = models.IntegerField()

    class Meta:
        db_table = "session_view_pin_overrides"
        constraints = [
            models.UniqueConstraint(fields=["project", "user", "view_id"], name="session_view_pin_overrides_project_id_user_id_view_id_key"),
        ]
        indexes = [
            models.Index(fields=["user"]),
            models.Index(fields=["project", "view_id"]),
        ]


class DefaultView(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="default_view", db_index=False)
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="default_views", null=True, db_index=False)
    view_name = models.TextField()
    view_id = models.TextField()
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "default_views"
        indexes = [
            models.Index(fields=["project", "view_name"]),
        ]


class Action(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="actions", db_index=False)
    type = models.TextField(choices=ActionType.choices)
    config = models.JSONField()
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "actions"
        indexes = [
            models.Index(fields=["project"]),
        ]


class Trigger(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="triggers", db_index=False)
    event_source = models.TextField(db_column="eventSource")
    event_actions = ArrayField(models.TextField(), db_column="eventActions")
    filter = models.JSONField(null=True)
    status = models.TextField(choices=JobConfigState.choices, default=JobConfigState.ACTIVE, db_default=JobConfigState.ACTIVE)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "triggers"
        indexes = [
            models.Index(fields=["project"]),
        ]


class Automation(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    name = models.TextField()
    trigger = models.ForeignKey("Trigger", on_delete=models.CASCADE, related_name="automations", db_index=False)
    action = models.ForeignKey("Action", on_delete=models.CASCADE, related_name="automations", db_index=False)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="automation", db_index=False)

    class Meta:
        db_table = "automations"
        indexes = [
            models.Index(fields=["project", "action", "trigger"]),
            models.Index(fields=["project", "name"]),
        ]


class AutomationExecution(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    source_id = models.TextField()
    automation = models.ForeignKey("Automation", on_delete=models.CASCADE, related_name="automation_execution", db_index=False)
    trigger = models.ForeignKey("Trigger", on_delete=models.CASCADE, related_name="automation_executions", db_index=False)
    action = models.ForeignKey("Action", on_delete=models.CASCADE, related_name="automation_executions", db_index=False)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="automation_executions", db_index=False)
    status = models.TextField(choices=ActionExecutionStatus.choices, default=ActionExecutionStatus.PENDING, db_default=ActionExecutionStatus.PENDING)
    input = models.JSONField()
    output = models.JSONField(null=True)
    started_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    finished_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    error = models.TextField(null=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "automation_executions"
        indexes = [
            models.Index(fields=["trigger"]),
            models.Index(fields=["action"]),
            models.Index(fields=["project"]),
        ]


class Monitor(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    created_by_user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="monitors_created", db_column="created_by", null=True, db_index=False)
    updated_by_user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="monitors_updated", db_column="updated_by", null=True, db_index=False)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="monitors", db_index=False)
    view = models.TextField(choices=MonitorView.choices)
    filters = models.JSONField()
    metric = models.JSONField()
    window_ms = models.BigIntegerField()
    cadence_ms = models.BigIntegerField()
    threshold_operator = models.TextField(choices=MonitorThresholdOperator.choices)
    alert_threshold = models.DecimalField(max_digits=65, decimal_places=30)
    warning_threshold = models.DecimalField(max_digits=65, decimal_places=30, null=True)
    severity = models.TextField(choices=MonitorSeverity.choices, default=MonitorSeverity.UNKNOWN, db_default=MonitorSeverity.UNKNOWN)
    severity_changed_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    no_data = models.JSONField()
    renotify = models.JSONField()
    notify_on_recovery = models.BooleanField(default=True, db_default=True)
    status = models.TextField(choices=MonitorStatus.choices, default=MonitorStatus.ACTIVE, db_default=MonitorStatus.ACTIVE)
    scheduler_batch_id = models.BigIntegerField()
    next_run_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    last_published_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    last_claimed_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    last_completed_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    name = models.TextField()
    tags = ArrayField(models.TextField(), default=list, db_default=[])
    trigger_ids = ArrayField(models.TextField(), default=list, db_default=[])
    alerted_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "monitors"
        indexes = [
            models.Index(fields=["project"]),
            models.Index(fields=["scheduler_batch_id"]),
            models.Index(fields=["next_run_at", "scheduler_batch_id"], name="monitors_scheduler_tick_idx"),
        ]


class SlackIntegration(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    project = models.OneToOneField("Project", on_delete=models.CASCADE, related_name="slack_integration")
    team_id = models.TextField()
    team_name = models.TextField()
    bot_token = models.TextField()
    bot_user_id = models.TextField()
    installer_user_id = models.TextField(null=True)
    installer_slack_user_id = models.TextField(null=True)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "slack_integrations"
        indexes = [
            models.Index(fields=["team_id"]),
        ]


class PendingDeletion(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="pending_deletion", db_index=False)
    object = models.TextField()
    object_id = models.TextField()
    is_deleted = models.BooleanField(default=False, db_default=False)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "pending_deletions"
        indexes = [
            models.Index(fields=["project", "object", "is_deleted", "object_id", "id"]),
            models.Index(fields=["object_id", "object"]),
        ]


class Survey(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    survey_name = models.TextField(choices=SurveyName.choices)
    response = models.JSONField()
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="surveys", null=True, db_index=False)
    user_email = models.TextField(null=True)
    org = models.ForeignKey("Organization", on_delete=models.CASCADE, related_name="surveys", null=True, db_index=False)

    class Meta:
        db_table = "surveys"


class CloudSpendAlert(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    org = models.ForeignKey("Organization", on_delete=models.CASCADE, related_name="cloud_spend_alerts", db_index=False)
    title = models.TextField()
    threshold = models.DecimalField(max_digits=65, decimal_places=30)
    triggered_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "cloud_spend_alerts"
        indexes = [
            models.Index(fields=["org"]),
        ]


class TopicClusteringRun(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="topic_clustering_runs", db_index=False)
    facet_id = models.TextField()
    facet_version = models.IntegerField()
    status = models.TextField(default="pending", db_default="pending")
    config = models.JSONField(default=dict)
    error = models.TextField(null=True)
    created_at = NativeDateTimeField(db_column_type="timestamptz(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    started_at = NativeDateTimeField(db_column_type="timestamptz(3)", null=True)
    finished_at = NativeDateTimeField(db_column_type="timestamptz(3)", null=True)
    topic_version_ids = ArrayField(models.TextField(), default=list, db_default=[])
    rule_id = models.TextField(null=True)
    batch_action_id = models.TextField(null=True)

    class Meta:
        db_table = "topic_clustering_runs"
        indexes = [
            models.Index(fields=["project", "facet_id", "status", "-facet_version", "-created_at", "-id"]),
            models.Index(fields=["project", "rule_id", "facet_id", "status"]),
            models.Index(fields=["project", "batch_action_id"]),
        ]


class EncryptionKey(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    version = models.IntegerField(unique=True)
    wrapped_key = models.BinaryField()
    provider = models.TextField()
    kek_ref = models.TextField()
    status = models.TextField(choices=EncryptionKeyStatus.choices, default=EncryptionKeyStatus.ACTIVE, db_default=EncryptionKeyStatus.ACTIVE)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "encryption_keys"


class Report(models.Model):
    id = models.TextField(primary_key=True, default=cuid_str)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="reports", db_index=False)
    owner = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="reports", null=True, db_index=False)
    visibility = models.TextField(choices=ReportVisibility.choices, default=ReportVisibility.PRIVATE, db_default=ReportVisibility.PRIVATE)
    title = models.TextField()
    created_at = UtcDateTimeField(db_column_type="timestamp(3)", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="timestamp(3)", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "reports"
        indexes = [
            models.Index(fields=["project", "owner"]),
        ]


class ReportVersion(models.Model):
    pk = models.CompositePrimaryKey("report_id", "version")
    report = models.ForeignKey("Report", on_delete=models.CASCADE, related_name="versions", db_index=False)
    version = models.IntegerField()
    author_id = models.TextField(null=True)
    edited_at = UtcDateTimeField(db_column_type="timestamp(3)", null=True)
    layout = models.JSONField(default=report_version_layout_default)

    class Meta:
        db_table = "report_versions"


class ReportVersionDocument(models.Model):
    pk = models.CompositePrimaryKey("report_id", "version", "document_id")
    report_id = models.TextField()
    document_id = models.TextField()
    version = models.IntegerField(db_column="report_version")
    title = models.TextField()
    properties = models.JSONField(default=dict)
    blocks = models.JSONField()
    deleted = models.BooleanField(default=False, db_default=False)
    """Tombstone: if this is the latest row at or before the requested revision,
    omit the document rather than falling back to an older row.
    """

    class Meta:
        db_table = "report_version_documents"
        indexes = [
            models.Index(fields=["report_id", "document_id", "-version"]),
        ]
