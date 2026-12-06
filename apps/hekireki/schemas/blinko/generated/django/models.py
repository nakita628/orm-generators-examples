import json
from datetime import datetime
from datetime import timezone as dt_timezone
from decimal import Decimal
from typing import Any, TypeVar

from django.conf import settings
from django.core.exceptions import FieldError
from django.db import models
from django.db.backends.base.base import BaseDatabaseWrapper
from django.db.models import functions as db_functions
from django.db.models.expressions import DatabaseDefault, RawSQL
from django.utils import timezone


class NativeDecimalField(models.DecimalField):  # type: ignore[type-arg]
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


class AutoNowDateTimeField(NativeDateTimeField):
    def stamp(self) -> datetime:
        return now_milliseconds()

    def pre_save(self, model_instance: models.Model, add: bool) -> Any:
        if not self.auto_now:
            return super().pre_save(model_instance, add)
        value = self.stamp()
        setattr(model_instance, self.attname, value)
        return value


class AutoIncrementField(models.IntegerField):  # type: ignore[type-arg]
    db_returning = True

    def __init__(self, *args: Any, **kwargs: Any) -> None:
        kwargs["blank"] = True
        kwargs["default"] = None
        super().__init__(*args, **kwargs)

    def deconstruct(self) -> Any:
        name, path, args, kwargs = super().deconstruct()
        del kwargs["blank"]
        kwargs.pop("default", None)
        return name, path, args, kwargs

    def get_internal_type(self) -> str:
        return "AutoField"

    def get_db_prep_value(self, value: Any, connection: BaseDatabaseWrapper, prepared: bool = False) -> Any:
        return value if prepared else self.get_prep_value(value)

    def db_type_suffix(self, connection: BaseDatabaseWrapper) -> str | None:
        return None if connection.vendor == "sqlite" else connection.data_types_suffix.get(self.get_internal_type())

    def pre_save(self, model_instance: models.Model, add: bool) -> Any:
        value = super().pre_save(model_instance, add)
        if value is not None and not isinstance(value, DatabaseDefault):
            return value
        if add:
            return DatabaseDefault(models.Value(None), output_field=self)
        return models.F(self.attname)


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


def now_milliseconds() -> datetime:
    now = timezone.now()
    return now.replace(microsecond=now.microsecond // 1000 * 1000)


class Accounts(models.Model):
    id = models.AutoField(primary_key=True)
    name = models.CharField(default="", db_default="")
    nickname = models.CharField(default="", db_default="")
    password = models.CharField(default="", db_default="")
    image = models.CharField(default="", db_default="")
    api_token = models.CharField(db_column="apiToken", default="", db_default="")
    description = models.TextField(default="", db_default="")
    note = models.IntegerField(default=0, db_default=0)
    role = models.CharField(default="", db_default="")
    login_type = models.CharField(db_column="loginType", default="", db_default="")
    link_account_id = models.IntegerField(null=True, db_column="linkAccountId")
    created_at = models.DateTimeField(db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = AutoNowDateTimeField(db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "accounts"


class Attachments(models.Model):
    id = models.AutoField(primary_key=True)
    is_share = models.BooleanField(db_column="isShare", default=False, db_default=False)
    share_password = models.CharField(db_column="sharePassword", default="", db_default="")
    name = models.CharField(default="", db_default="")
    path = models.CharField(default="", db_default="")
    size = NativeDecimalField(max_digits=65, decimal_places=30, db_column_type="decimal", default=Decimal("0"), db_default=Decimal("0"))
    type = models.CharField(default="", db_default="")
    note = models.ForeignKey("Notes", on_delete=models.SET_NULL, related_name="attachments", db_column="noteId", null=True, db_index=False)
    account = models.ForeignKey("Accounts", on_delete=models.SET_NULL, related_name="attachments", db_column="accountId", null=True, db_index=False)
    sort_order = models.IntegerField(db_column="sortOrder", default=0, db_default=0)
    created_at = models.DateTimeField(db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = AutoNowDateTimeField(db_column="updatedAt", auto_now=True)
    perfix_path = models.CharField(null=True, db_column="perfixPath", default="", db_default="")
    depth = models.IntegerField(null=True)
    metadata = PlainJSONField(null=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "attachments"


class Config(models.Model):
    id = models.AutoField(primary_key=True)
    key = models.CharField(default="", db_default="")
    config = PlainJSONField(null=True)
    user = models.ForeignKey("Accounts", on_delete=models.SET_NULL, related_name="configs", db_column="userId", null=True, db_index=False)

    class Meta:
        db_table = "config"


class Notes(models.Model):
    id = models.AutoField(primary_key=True)
    type = models.IntegerField(default=0, db_default=0)
    content = models.CharField(default="", db_default="")
    is_archived = models.BooleanField(db_column="isArchived", default=False, db_default=False)
    is_recycle = models.BooleanField(db_column="isRecycle", default=False, db_default=False)
    is_share = models.BooleanField(db_column="isShare", default=False, db_default=False)
    is_top = models.BooleanField(db_column="isTop", default=False, db_default=False)
    is_reviewed = models.BooleanField(db_column="isReviewed", default=False, db_default=False)
    share_password = models.CharField(db_column="sharePassword", default="", db_default="")
    share_encrypted_url = models.CharField(null=True, db_column="shareEncryptedUrl")
    share_expiry_date = models.DateTimeField(null=True, db_column="shareExpiryDate")
    share_max_view = models.IntegerField(null=True, db_column="shareMaxView", default=0, db_default=0)
    share_view_count = models.IntegerField(null=True, db_column="shareViewCount", default=0, db_default=0)
    metadata = PlainJSONField(null=True)
    account = models.ForeignKey("Accounts", on_delete=models.SET_NULL, related_name="notes", db_column="accountId", null=True, db_index=False)
    sort_order = models.IntegerField(db_column="sortOrder", default=0, db_default=0)
    created_at = models.DateTimeField(db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = AutoNowDateTimeField(db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "notes"


class Comments(models.Model):
    id = models.AutoField(primary_key=True)
    content = models.TextField()
    account = models.ForeignKey("Accounts", on_delete=models.SET_NULL, related_name="comments", db_column="accountId", null=True, db_index=False)
    guest_name = models.CharField(null=True, db_column="guestName")
    guest_ip = models.CharField(null=True, db_column="guestIP")
    guest_ua = models.CharField(null=True, db_column="guestUA")
    note = models.ForeignKey("Notes", on_delete=models.RESTRICT, related_name="comments", db_column="noteId", db_index=False)
    parent = models.ForeignKey("self", on_delete=models.SET_NULL, related_name="replies", db_column="parentId", null=True, db_index=False)
    created_at = models.DateTimeField(db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = AutoNowDateTimeField(db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "comments"


class Tag(models.Model):
    id = models.AutoField(primary_key=True)
    name = models.CharField(default="", db_default="")
    icon = models.CharField(default="", db_default="")
    parent = models.IntegerField(default=0, db_default=0)
    account = models.ForeignKey("Accounts", on_delete=models.SET_NULL, related_name="tags", db_column="accountId", null=True, db_index=False)
    created_at = models.DateTimeField(db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = AutoNowDateTimeField(db_column="updatedAt", auto_now=True)
    sort_order = models.IntegerField(db_column="sortOrder", default=0, db_default=0)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "tag"


class TagsToNote(models.Model):
    pk = models.CompositePrimaryKey("note_id", "tag_id")
    id = AutoIncrementField()
    note = models.ForeignKey("Notes", on_delete=models.RESTRICT, related_name="tags", db_column="noteId", db_index=False, default=0, db_default=0)
    tag = models.ForeignKey("Tag", on_delete=models.RESTRICT, related_name="tags_to_note", db_column="tagId", db_index=False, default=0, db_default=0)

    class Meta:
        db_table = "tagsToNote"


class NoteReference(models.Model):
    id = models.AutoField(primary_key=True)
    from_note = models.ForeignKey("Notes", on_delete=models.RESTRICT, related_name="references", db_column="fromNoteId", db_index=False)
    to_note = models.ForeignKey("Notes", on_delete=models.RESTRICT, related_name="referenced_by", db_column="toNoteId", db_index=False)
    created_at = models.DateTimeField(db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))

    class Meta:
        db_table = "noteReference"
        constraints = [
            models.UniqueConstraint(fields=["from_note", "to_note"], name="noteReference_fromNoteId_toNoteId_key"),
        ]


class Follows(models.Model):
    id = models.AutoField(primary_key=True)
    site_name = models.CharField(null=True, db_column="siteName")
    site_url = models.CharField(db_column="siteUrl")
    site_avatar = models.CharField(null=True, db_column="siteAvatar")
    description = models.TextField(null=True)
    created_at = models.DateTimeField(db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = AutoNowDateTimeField(db_column="updatedAt", auto_now=True)
    follow_type = models.CharField(db_column="followType", default="following", db_default="following")
    account = models.ForeignKey("Accounts", on_delete=models.RESTRICT, related_name="follows", db_column="accountId", db_index=False)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "follows"


class Notifications(models.Model):
    id = models.AutoField(primary_key=True)
    type = models.CharField()
    title = models.CharField()
    content = models.TextField()
    metadata = PlainJSONField(null=True)
    is_read = models.BooleanField(db_column="isRead", default=False, db_default=False)
    account = models.ForeignKey("Accounts", on_delete=models.RESTRICT, related_name="notifications", db_column="accountId", db_index=False)
    created_at = models.DateTimeField(db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = AutoNowDateTimeField(db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "notifications"


class Cache(models.Model):
    id = models.AutoField(primary_key=True)
    key = models.CharField(unique=True)
    value = PlainJSONField()
    created_at = models.DateTimeField(db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = AutoNowDateTimeField(db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "cache"


class Plugin(models.Model):
    id = models.AutoField(primary_key=True)
    metadata = PlainJSONField()
    path = models.CharField()
    is_use = models.BooleanField(db_column="isUse", default=True, db_default=True)
    is_dev = models.BooleanField(db_column="isDev", default=False, db_default=False)
    created_at = models.DateTimeField(db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = AutoNowDateTimeField(db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "plugin"


class Conversation(models.Model):
    id = models.AutoField(primary_key=True)
    title = models.CharField(max_length=255, default="", db_default="")
    is_share = models.BooleanField(db_column="isShare", default=False, db_default=False)
    account = models.ForeignKey("Accounts", on_delete=models.RESTRICT, related_name="conversations", db_column="accountId", db_index=False)
    created_at = models.DateTimeField(db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = AutoNowDateTimeField(db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "conversation"
        indexes = [
            models.Index(fields=["account"]),
        ]


class Message(models.Model):
    id = models.AutoField(primary_key=True)
    content = models.TextField()
    role = models.CharField(max_length=50)
    conversation = models.ForeignKey("Conversation", on_delete=models.RESTRICT, related_name="messages", db_column="conversationId", db_index=False)
    created_at = models.DateTimeField(db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = AutoNowDateTimeField(db_column="updatedAt", auto_now=True)
    metadata = PlainJSONField(null=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "message"
        indexes = [
            models.Index(fields=["conversation"]),
        ]


class NoteHistory(models.Model):
    id = models.AutoField(primary_key=True)
    note = models.ForeignKey("Notes", on_delete=models.CASCADE, related_name="histories", db_column="noteId", db_index=False)
    content = models.TextField()
    metadata = PlainJSONField(null=True)
    version = models.IntegerField()
    account_id = models.IntegerField(null=True, db_column="accountId")
    created_at = models.DateTimeField(db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))

    class Meta:
        db_table = "noteHistory"
        indexes = [
            models.Index(fields=["note"]),
            models.Index(fields=["account_id"]),
        ]


class NoteInternalShare(models.Model):
    id = models.AutoField(primary_key=True)
    note = models.ForeignKey("Notes", on_delete=models.CASCADE, related_name="internal_shares", db_column="noteId", db_index=False)
    account = models.ForeignKey("Accounts", on_delete=models.RESTRICT, related_name="shared_notes", db_column="accountId", db_index=False)
    can_edit = models.BooleanField(db_column="canEdit", default=True, db_default=True)
    created_at = models.DateTimeField(db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = AutoNowDateTimeField(db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "noteInternalShare"
        constraints = [
            models.UniqueConstraint(fields=["note", "account"], name="noteInternalShare_noteId_accountId_key"),
        ]
        indexes = [
            models.Index(fields=["note"]),
            models.Index(fields=["account"]),
        ]


class Session(models.Model):
    id = models.TextField(primary_key=True, default=None)
    sid = models.TextField(unique=True)
    data = models.TextField()
    expires_at = UtcDateTimeField(db_column_type="timestamp(3)", db_column="expiresAt")
    created_at = models.DateTimeField(db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = AutoNowDateTimeField(db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "session"
        indexes = [
            models.Index(fields=["expires_at"]),
        ]


class AiProviders(models.Model):
    id = models.AutoField(primary_key=True)
    title = models.CharField(max_length=255)
    provider = models.CharField(max_length=50)
    base_url = models.CharField(max_length=500, null=True, db_column="baseURL")
    api_key = models.CharField(max_length=500, null=True, db_column="apiKey")
    config = PlainJSONField(null=True)
    sort_order = models.IntegerField(db_column="sortOrder", default=0, db_default=0)
    created_at = models.DateTimeField(db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = AutoNowDateTimeField(db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "aiProviders"


class AiModels(models.Model):
    id = models.AutoField(primary_key=True)
    provider = models.ForeignKey("AiProviders", on_delete=models.CASCADE, related_name="models", db_column="providerId", db_index=False)
    title = models.CharField(max_length=255)
    model_key = models.CharField(max_length=255, db_column="modelKey")
    capabilities = PlainJSONField()
    config = PlainJSONField(null=True)
    sort_order = models.IntegerField(db_column="sortOrder", default=0, db_default=0)
    created_at = models.DateTimeField(db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = AutoNowDateTimeField(db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "aiModels"
        indexes = [
            models.Index(fields=["provider"]),
        ]


class AiScheduledTask(models.Model):
    id = models.AutoField(primary_key=True)
    name = models.CharField(max_length=255)
    prompt = models.TextField()
    schedule = models.CharField(max_length=100)
    is_enabled = models.BooleanField(db_column="isEnabled", default=True, db_default=True)
    last_run = models.DateTimeField(null=True, db_column="lastRun")
    last_result = PlainJSONField(null=True, db_column="lastResult")
    account = models.ForeignKey("Accounts", on_delete=models.RESTRICT, related_name="ai_scheduled_tasks", db_column="accountId", db_index=False)
    created_at = models.DateTimeField(db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = AutoNowDateTimeField(db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "aiScheduledTask"
        indexes = [
            models.Index(fields=["account"]),
        ]


class McpServers(models.Model):
    id = models.AutoField(primary_key=True)
    name = models.CharField(max_length=255)
    description = models.TextField(null=True)
    type = models.CharField(max_length=50)
    command = models.TextField(null=True)
    args = PlainJSONField(null=True)
    url = models.CharField(max_length=500, null=True)
    env = PlainJSONField(null=True)
    headers = PlainJSONField(null=True)
    is_enabled = models.BooleanField(db_column="isEnabled", default=True, db_default=True)
    created_at = models.DateTimeField(db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = AutoNowDateTimeField(db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "mcpServers"


class Fonts(models.Model):
    id = models.AutoField(primary_key=True)
    name = models.CharField(max_length=255, unique=True)
    display_name = models.CharField(max_length=255, db_column="displayName")
    url = models.TextField(null=True)
    file_data = models.BinaryField(null=True, db_column="fileData")
    is_local = models.BooleanField(db_column="isLocal", default=False, db_default=False)
    is_system = models.BooleanField(db_column="isSystem", default=False, db_default=False)
    weights = PlainJSONField()
    category = models.CharField(max_length=50, default="sans-serif", db_default="sans-serif")
    sort_order = models.IntegerField(db_column="sortOrder", default=0, db_default=0)
    created_at = models.DateTimeField(db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP", []))
    updated_at = AutoNowDateTimeField(db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "fonts"
        constraints = [
            models.UniqueConstraint(fields=["name"], name="fonts_name_key"),
        ]
