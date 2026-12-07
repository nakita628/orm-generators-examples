from datetime import datetime
from datetime import timezone as dt_timezone
from typing import Any, TypeVar

import cuid  # type: ignore[import-untyped, unused-ignore]
from django.conf import settings
from django.db import models
from django.db.backends.base.base import BaseDatabaseWrapper
from django.db.models.expressions import RawSQL
from django.utils import timezone


def _truncated_microsecond(microsecond: int, column_type: str) -> int:
    step: int = 10 ** (6 - int(column_type.partition("(")[2].rstrip(")") or 0))
    return microsecond // step * step


class NativeTextField(models.TextField):  # type: ignore[type-arg]
    def __init__(self, *args: Any, db_column_type: str | None = None, **kwargs: Any) -> None:
        self.db_column_type = db_column_type
        super().__init__(*args, **kwargs)

    def deconstruct(self) -> Any:
        name, path, args, kwargs = super().deconstruct()
        if self.db_column_type is not None:
            kwargs["db_column_type"] = self.db_column_type
        return name, path, args, kwargs

    def db_type(self, connection: BaseDatabaseWrapper) -> str | None:
        if self.db_column_type is not None and connection.vendor == "mysql":
            return self.db_column_type
        return super().db_type(connection)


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
        if self.db_column_type is not None and connection.vendor == "mysql":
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

    def get_db_prep_save(self, value: Any, connection: BaseDatabaseWrapper) -> Any:
        value = self.get_prep_value(value)
        if connection.vendor == "mysql" and self.db_column_type is not None and hasattr(value, "microsecond"):
            value = value.replace(microsecond=_truncated_microsecond(value.microsecond, self.db_column_type))
        return super().get_db_prep_save(value, connection)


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


def cuid_str() -> str:
    return str(cuid.cuid())


def now_milliseconds() -> datetime:
    now = timezone.now()
    return now.replace(microsecond=now.microsecond // 1000 * 1000)


class FolderType(models.TextChoices):
    default = "default"
    mega = "mega"


class FolderAccessLevel(models.TextChoices):
    read = "read"
    write = "write"


class FolderUserRole(models.TextChoices):
    owner = "owner"
    editor = "editor"
    viewer = "viewer"


class InvoiceStatus(models.TextChoices):
    processing = "processing"
    completed = "completed"
    failed = "failed"


class InvoiceType(models.TextChoices):
    domainRenewal = "domainRenewal"


class PaymentMethod(models.TextChoices):
    card = "card"
    ach = "ach"
    ach_fast = "ach_fast"
    sepa = "sepa"
    acss = "acss"


class WebhookReceiver(models.TextChoices):
    user = "user"
    zapier = "zapier"
    make = "make"
    slack = "slack"
    segment = "segment"


class LinkScope(models.TextChoices):
    workspace = "workspace"
    folders = "folders"
    links = "links"


class PlanPeriod(models.TextChoices):
    monthly = "monthly"
    yearly = "yearly"
    quarterly = "quarterly"
    biweekly = "biweekly"


class StripeConnectMode(models.TextChoices):
    live = "live"
    test = "test"
    sandbox = "sandbox"


class WorkspaceRole(models.TextChoices):
    owner = "owner"
    member = "member"
    viewer = "viewer"
    billing = "billing"


class Customer(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=None)
    name = models.CharField(max_length=191, null=True)
    email = models.CharField(max_length=191, null=True)
    normalized_email = models.CharField(max_length=191, null=True, db_column="normalizedEmail")
    avatar = NativeTextField(db_column_type="text", null=True)
    external_id = models.CharField(max_length=191, null=True, db_column="externalId")
    stripe_customer_id = models.CharField(max_length=191, null=True, unique=True, db_column="stripeCustomerId")
    link = models.ForeignKey("Link", on_delete=models.SET_NULL, related_name="customers", db_column="linkId", null=True, db_index=False)
    click_id = models.CharField(max_length=191, null=True, db_column="clickId")
    clicked_at = UtcDateTimeField(db_column_type="datetime(3)", null=True, db_column="clickedAt")
    country = models.CharField(max_length=191, null=True)
    sales = models.IntegerField(default=0, db_default=0)
    sale_amount = models.BigIntegerField(db_column="saleAmount", default=0, db_default=0)
    first_sale_at = UtcDateTimeField(db_column_type="datetime(3)", null=True, db_column="firstSaleAt")
    subscription_canceled_at = UtcDateTimeField(db_column_type="datetime(3)", null=True, db_column="subscriptionCanceledAt")
    project = models.ForeignKey("Project", on_delete=models.RESTRICT, related_name="customers", db_column="projectId", db_index=False)
    project_connect_id = models.CharField(max_length=191, null=True, db_column="projectConnectId")
    created_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="datetime(3)", db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "Customer"
        constraints = [
            models.UniqueConstraint(fields=["project", "external_id"], name="Customer_projectId_externalId_key"),
        ]
        indexes = [
            models.Index(fields=["project", "email"]),
            models.Index(fields=["project", "normalized_email"]),
            models.Index(fields=["project", "created_at"]),
            models.Index(fields=["project", "sale_amount"]),
            models.Index(fields=["project", "first_sale_at"]),
            models.Index(fields=["project", "subscription_canceled_at"]),
            models.Index(fields=["link"]),
            models.Index(fields=["country"]),
            models.Index(fields=["email", "name"]),
        ]


class Dashboard(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=None)
    link = models.OneToOneField("Link", on_delete=models.CASCADE, related_name="dashboard", db_column="linkId", null=True)
    folder = models.OneToOneField("Folder", on_delete=models.CASCADE, related_name="dashboard", db_column="folderId", null=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="dashboards", db_column="projectId", null=True, db_index=False)
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="dashboards", db_column="userId", null=True, db_index=False)
    do_index = models.BooleanField(db_column="doIndex", default=False, db_default=False)
    password = models.CharField(max_length=191, null=True)
    show_conversions = models.BooleanField(db_column="showConversions", default=False, db_default=False)
    created_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="datetime(3)", db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "Dashboard"
        indexes = [
            models.Index(fields=["project"]),
            models.Index(fields=["user"]),
        ]


class Domain(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=cuid_str)
    slug = models.CharField(max_length=191, unique=True)
    verified = models.BooleanField(default=False, db_default=False)
    placeholder = models.CharField(max_length=191, null=True)
    expired_url = models.TextField(null=True, db_column="expiredUrl")
    not_found_url = models.TextField(null=True, db_column="notFoundUrl")
    primary = models.BooleanField(default=False, db_default=False)
    archived = models.BooleanField(default=False, db_default=False)
    last_checked = UtcDateTimeField(db_column_type="datetime(3)", db_column="lastChecked", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))
    logo = models.CharField(max_length=191, null=True)
    apple_app_site_association = models.JSONField(null=True, db_column="appleAppSiteAssociation")
    asset_links = models.JSONField(null=True, db_column="assetLinks")
    deepview_data = models.JSONField(null=True, db_column="deepviewData", default=dict)
    link_retention_days = models.IntegerField(null=True, db_column="linkRetentionDays")
    created_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="datetime(3)", db_column="updatedAt", auto_now=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="domains", db_column="projectId", null=True, db_index=False)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "Domain"
        indexes = [
            models.Index(fields=["project"]),
            models.Index(fields=["last_checked"]),
        ]


class RegisteredDomain(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=cuid_str)
    slug = models.CharField(max_length=191)
    project = models.ForeignKey("Project", on_delete=models.RESTRICT, related_name="registered_domains", db_column="projectId", db_index=False)
    domain = models.OneToOneField("Domain", on_delete=models.SET_NULL, related_name="registered_domain", db_column="domainId", null=True)
    auto_renewal_disabled_at = UtcDateTimeField(db_column_type="datetime(3)", null=True, db_column="autoRenewalDisabledAt")
    renewal_fee = models.IntegerField(db_column="renewalFee", default=1200, db_default=1200)
    expires_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="expiresAt")
    created_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="datetime(3)", db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "RegisteredDomain"
        indexes = [
            models.Index(fields=["project"]),
            models.Index(fields=["expires_at"]),
        ]


class DefaultDomains(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=cuid_str)
    dubsh = models.BooleanField(default=True, db_default=True)
    chatgpt = models.BooleanField(default=True, db_default=True)
    sptifi = models.BooleanField(default=True, db_default=True)
    gitnew = models.BooleanField(default=True, db_default=True)
    callink = models.BooleanField(default=True, db_default=True)
    amznid = models.BooleanField(default=True, db_default=True)
    ggllink = models.BooleanField(default=True, db_default=True)
    figpage = models.BooleanField(default=True, db_default=True)
    loooooooong = models.BooleanField(default=False, db_default=False)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="default_domains", db_column="projectId", db_index=False)

    class Meta:
        db_table = "DefaultDomains"


class Folder(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=None)
    name = models.CharField(max_length=191)
    description = NativeTextField(db_column_type="text", null=True)
    project = models.ForeignKey("Project", on_delete=models.RESTRICT, related_name="folders", db_column="projectId", db_index=False)
    type = models.TextField(choices=FolderType.choices, default=FolderType.default, db_default=FolderType.default)
    access_level = models.TextField(choices=FolderAccessLevel.choices, null=True, db_column="accessLevel")
    created_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="datetime(3)", db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "Folder"
        constraints = [
            models.UniqueConstraint(fields=["name", "project"], name="Folder_name_projectId_key"),
        ]
        indexes = [
            models.Index(fields=["project"]),
        ]


class FolderUser(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=cuid_str)
    folder = models.ForeignKey("Folder", on_delete=models.CASCADE, related_name="users", db_column="folderId", db_index=False)
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="folders", db_column="userId", db_index=False)
    role = models.TextField(choices=FolderUserRole.choices, null=True)
    created_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="datetime(3)", db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "FolderUser"
        constraints = [
            models.UniqueConstraint(fields=["folder", "user"], name="FolderUser_folderId_userId_key"),
        ]
        indexes = [
            models.Index(fields=["user"]),
        ]


class FolderAccessRequest(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=cuid_str)
    folder = models.ForeignKey("Folder", on_delete=models.CASCADE, related_name="access_requests", db_column="folderId", db_index=False)
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="folder_access_requests", db_column="userId", db_index=False)
    created_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))

    class Meta:
        db_table = "FolderAccessRequest"
        constraints = [
            models.UniqueConstraint(fields=["folder", "user"], name="FolderAccessRequest_folderId_userId_key"),
        ]
        indexes = [
            models.Index(fields=["user"]),
        ]


class Integration(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=cuid_str)
    user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="integrations", db_column="userId", null=True, db_index=False)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="integrations", db_column="projectId", db_index=False)
    name = models.CharField(max_length=191)
    slug = models.CharField(max_length=191, unique=True)
    description = models.CharField(max_length=191, null=True)
    readme = models.TextField(null=True)
    developer = models.CharField(max_length=191)
    website = models.CharField(max_length=191)
    logo = models.CharField(max_length=191, null=True)
    screenshots = models.JSONField(null=True)
    verified = models.BooleanField(default=False, db_default=False)
    install_url = NativeTextField(db_column_type="text", null=True, db_column="installUrl")
    guide_url = NativeTextField(db_column_type="text", null=True, db_column="guideUrl")
    category = models.CharField(max_length=191, null=True)
    coming_soon = models.BooleanField(db_column="comingSoon", default=False, db_default=False)
    created_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="datetime(3)", db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "Integration"
        indexes = [
            models.Index(fields=["project"]),
            models.Index(fields=["user"]),
        ]


class InstalledIntegration(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=cuid_str)
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="installed_integrations", db_column="userId", db_index=False)
    integration = models.ForeignKey("Integration", on_delete=models.CASCADE, related_name="installations", db_column="integrationId", db_index=False)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="installed_integrations", db_column="projectId", db_index=False)
    created_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="datetime(3)", db_column="updatedAt", auto_now=True)
    credentials = models.JSONField(null=True)
    settings = models.JSONField(null=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "InstalledIntegration"
        constraints = [
            models.UniqueConstraint(fields=["user", "integration", "project"], name="InstalledIntegration_userId_integrationId_projectId_key"),
        ]
        indexes = [
            models.Index(fields=["project"]),
            models.Index(fields=["integration"]),
        ]


class Invoice(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=None)
    workspace = models.ForeignKey("Project", on_delete=models.RESTRICT, related_name="invoices", db_column="workspaceId", db_index=False)
    number = models.CharField(max_length=191, null=True, unique=True)
    status = models.TextField(choices=InvoiceStatus.choices, default=InvoiceStatus.processing, db_default=InvoiceStatus.processing)
    type = models.TextField(choices=InvoiceType.choices, default=InvoiceType.domainRenewal, db_default=InvoiceType.domainRenewal)
    payment_method = models.TextField(choices=PaymentMethod.choices, null=True, db_column="paymentMethod")
    amount = models.IntegerField(default=0, db_default=0)
    fee = models.IntegerField(default=0, db_default=0)
    refunded_amount = models.IntegerField(db_column="refundedAmount", default=0, db_default=0)
    total = models.IntegerField(default=0, db_default=0)
    receipt_url = NativeTextField(db_column_type="text", null=True, db_column="receiptUrl")
    refund_reason = NativeTextField(db_column_type="text", null=True, db_column="refundReason")
    failed_reason = NativeTextField(db_column_type="text", null=True, db_column="failedReason")
    registered_domains = models.JSONField(null=True, db_column="registeredDomains")
    stripe_charge_metadata = models.JSONField(null=True, db_column="stripeChargeMetadata")
    failed_attempts = models.IntegerField(db_column="failedAttempts", default=0, db_default=0)
    created_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))
    paid_at = UtcDateTimeField(db_column_type="datetime(3)", null=True, db_column="paidAt")

    class Meta:
        db_table = "Invoice"
        indexes = [
            models.Index(fields=["workspace"]),
        ]


class JacksonIndex(models.Model):
    id = models.AutoField(primary_key=True)
    key = models.CharField(max_length=250)
    store_key = models.CharField(max_length=250, db_column="storeKey")

    class Meta:
        db_table = "jackson_index"
        indexes = [
            models.Index(fields=["key", "store_key"]),
        ]


class JacksonStore(models.Model):
    key = models.CharField(max_length=250, primary_key=True, default=None)
    value = NativeTextField(db_column_type="text")
    iv = models.CharField(max_length=64, null=True)
    tag = models.CharField(max_length=64, null=True)
    namespace = models.CharField(max_length=64, null=True)
    created_at = UtcDateTimeField(db_column_type="timestamp(0)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(0)", []))
    modified_at = UtcDateTimeField(db_column_type="timestamp(0)", null=True, db_column="modifiedAt")

    class Meta:
        db_table = "jackson_store"
        indexes = [
            models.Index(fields=["namespace"]),
        ]


class JacksonTtl(models.Model):
    key = models.CharField(max_length=250, primary_key=True, default=None)
    expires_at = models.BigIntegerField(db_column="expiresAt")

    class Meta:
        db_table = "jackson_ttl"
        indexes = [
            models.Index(fields=["expires_at"]),
        ]


class Job(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=None)
    name = models.CharField(max_length=191)
    payload = models.JSONField()
    options = models.JSONField(null=True)
    scheduled_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="scheduledAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))
    attempts = models.IntegerField(default=0, db_default=0)
    last_error = NativeTextField(db_column_type="text", null=True, db_column="lastError")
    created_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="datetime(3)", db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "Job"
        indexes = [
            models.Index(fields=["scheduled_at", "attempts"]),
        ]


class Link(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=None)
    short_domain = models.ForeignKey("Domain", on_delete=models.RESTRICT, related_name="links", to_field="slug", db_column="domain", db_index=False)
    key = models.CharField(max_length=191)
    url = models.TextField()
    short_link = models.CharField(max_length=400, unique=True, db_column="shortLink")
    archived = models.BooleanField(default=False, db_default=False)
    expires_at = UtcDateTimeField(db_column_type="datetime(3)", null=True, db_column="expiresAt")
    expired_url = NativeTextField(db_column_type="text", null=True, db_column="expiredUrl")
    disabled_at = UtcDateTimeField(db_column_type="datetime(3)", null=True, db_column="disabledAt")
    password = models.CharField(max_length=191, null=True)
    track_conversion = models.BooleanField(db_column="trackConversion", default=False, db_default=False)
    proxy = models.BooleanField(default=False, db_default=False)
    title = models.CharField(max_length=191, null=True)
    description = models.CharField(max_length=280, null=True)
    image = models.TextField(null=True)
    video = NativeTextField(db_column_type="text", null=True)
    utm_source = models.CharField(max_length=255, null=True)
    utm_medium = models.CharField(max_length=255, null=True)
    utm_campaign = models.CharField(max_length=255, null=True)
    utm_term = models.CharField(max_length=255, null=True)
    utm_content = models.CharField(max_length=255, null=True)
    rewrite = models.BooleanField(default=False, db_default=False)
    link_retention_cleanup_disabled_at = UtcDateTimeField(db_column_type="datetime(3)", null=True, db_column="linkRetentionCleanupDisabledAt")
    do_index = models.BooleanField(db_column="doIndex", default=False, db_default=False)
    ios = NativeTextField(db_column_type="text", null=True)
    android = NativeTextField(db_column_type="text", null=True)
    geo = models.JSONField(null=True)
    test_variants = models.JSONField(null=True, db_column="testVariants")
    test_started_at = UtcDateTimeField(db_column_type="datetime(3)", null=True, db_column="testStartedAt")
    test_completed_at = UtcDateTimeField(db_column_type="datetime(3)", null=True, db_column="testCompletedAt")
    user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="links", db_column="userId", null=True, db_index=False)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="links", db_column="projectId", null=True, db_index=False)
    folder = models.ForeignKey("Folder", on_delete=models.SET_NULL, related_name="links", db_column="folderId", null=True, db_index=False)
    external_id = models.CharField(max_length=191, null=True, db_column="externalId")
    tenant_id = models.CharField(max_length=191, null=True, db_column="tenantId")
    public_stats = models.BooleanField(db_column="publicStats", default=False, db_default=False)
    clicks = models.IntegerField(default=0, db_default=0)
    leads = models.IntegerField(default=0, db_default=0)
    conversions = models.IntegerField(default=0, db_default=0)
    sales = models.IntegerField(default=0, db_default=0)
    sale_amount = models.BigIntegerField(db_column="saleAmount", default=0, db_default=0)
    last_clicked = UtcDateTimeField(db_column_type="datetime(3)", null=True, db_column="lastClicked")
    last_lead_at = UtcDateTimeField(db_column_type="datetime(3)", null=True, db_column="lastLeadAt")
    last_conversion_at = UtcDateTimeField(db_column_type="datetime(3)", null=True, db_column="lastConversionAt")
    created_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="datetime(3)", db_column="updatedAt", auto_now=True)
    comments = NativeTextField(db_column_type="text", null=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "Link"
        constraints = [
            models.UniqueConstraint(fields=["short_domain", "key"], name="Link_domain_key_key"),
            models.UniqueConstraint(fields=["project", "external_id"], name="Link_projectId_externalId_key"),
        ]
        indexes = [
            models.Index(fields=["project", "tenant_id"]),
            models.Index(fields=["project", "url"]),
            models.Index(fields=["project", "folder", "archived", "-created_at"]),
            models.Index(fields=["short_domain", "created_at"]),
            models.Index(fields=["folder"]),
            models.Index(fields=["user"]),
        ]


class YearInReview(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=cuid_str)
    year = models.IntegerField()
    total_links = models.IntegerField(db_column="totalLinks")
    total_clicks = models.IntegerField(db_column="totalClicks")
    top_links = models.JSONField(db_column="topLinks")
    top_countries = models.JSONField(db_column="topCountries")
    workspace = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="year_in_reviews", db_column="workspaceId", db_index=False)
    created_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))
    sent_at = UtcDateTimeField(db_column_type="datetime(3)", null=True, db_column="sentAt")

    class Meta:
        db_table = "YearInReview"
        indexes = [
            models.Index(fields=["workspace"]),
        ]


class UserNotificationPreferences(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=cuid_str)
    user = models.OneToOneField("User", on_delete=models.CASCADE, related_name="notification_preferences", db_column="userId")
    dub_links = models.BooleanField(db_column="dubLinks", default=True, db_default=True)

    class Meta:
        db_table = "UserNotificationPreferences"


class NotificationPreference(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=cuid_str)
    project_user = models.OneToOneField("ProjectUsers", on_delete=models.CASCADE, related_name="notification_preference", db_column="projectUserId")
    link_usage_summary = models.BooleanField(db_column="linkUsageSummary", default=True, db_default=True)
    domain_configuration_updates = models.BooleanField(db_column="domainConfigurationUpdates", default=True, db_default=True)

    class Meta:
        db_table = "NotificationPreference"


class OAuthApp(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=None)
    integration = models.OneToOneField("Integration", on_delete=models.CASCADE, related_name="o_auth_app", db_column="integrationId")
    client_id = models.CharField(max_length=191, unique=True, db_column="clientId")
    hashed_client_secret = models.CharField(max_length=191, db_column="hashedClientSecret")
    partial_client_secret = models.CharField(max_length=191, db_column="partialClientSecret")
    redirect_uris = models.JSONField(db_column="redirectUris")
    pkce = models.BooleanField(default=False, db_default=False)

    class Meta:
        db_table = "OAuthApp"


class OAuthCode(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=cuid_str)
    o_auth_app = models.ForeignKey("OAuthApp", on_delete=models.CASCADE, related_name="o_auth_codes", to_field="client_id", db_column="clientId", db_index=False)
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="o_auth_codes", db_column="userId", db_index=False)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="o_auth_codes", db_column="projectId", db_index=False)
    code = models.CharField(max_length=191, unique=True)
    scopes = NativeTextField(db_column_type="text", null=True)
    redirect_uri = models.CharField(max_length=191, db_column="redirectUri")
    code_challenge = models.CharField(max_length=191, null=True, db_column="codeChallenge")
    code_challenge_method = models.CharField(max_length=191, null=True, db_column="codeChallengeMethod")
    expires_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="expiresAt")
    created_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))

    class Meta:
        db_table = "OAuthCode"
        indexes = [
            models.Index(fields=["o_auth_app"]),
            models.Index(fields=["user"]),
            models.Index(fields=["project"]),
        ]


class OAuthRefreshToken(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=cuid_str)
    installed_integration = models.ForeignKey("InstalledIntegration", on_delete=models.CASCADE, related_name="refresh_tokens", db_column="installationId", db_index=False)
    access_token = models.ForeignKey("RestrictedToken", on_delete=models.CASCADE, related_name="refresh_tokens", db_column="accessTokenId", db_index=False)
    hashed_refresh_token = models.CharField(max_length=191, unique=True, db_column="hashedRefreshToken")
    expires_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="expiresAt")
    created_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))

    class Meta:
        db_table = "OAuthRefreshToken"
        indexes = [
            models.Index(fields=["installed_integration"]),
            models.Index(fields=["access_token"]),
        ]


class User(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=cuid_str)
    name = models.CharField(max_length=191, null=True)
    email = models.CharField(max_length=191, null=True, unique=True)
    email_verified = UtcDateTimeField(db_column_type="datetime(3)", null=True, db_column="emailVerified")
    image = models.CharField(max_length=191, null=True)
    is_machine = models.BooleanField(db_column="isMachine", default=False, db_default=False)
    created_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))
    password_hash = models.CharField(max_length=191, null=True, db_column="passwordHash")
    invalid_login_attempts = models.IntegerField(db_column="invalidLoginAttempts", default=0, db_default=0)
    locked_at = UtcDateTimeField(db_column_type="datetime(3)", null=True, db_column="lockedAt")
    default_workspace = models.CharField(max_length=191, null=True, db_column="defaultWorkspace")
    source = models.CharField(max_length=191, null=True)
    sent_mail = models.BooleanField(db_column="sentMail", default=False, db_default=False)

    class Meta:
        db_table = "User"
        indexes = [
            models.Index(fields=["created_at"]),
            models.Index(fields=["default_workspace"]),
            models.Index(fields=["source"]),
            models.Index(fields=["sent_mail"]),
        ]


class Account(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=cuid_str)
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="accounts", db_column="userId", db_index=False)
    type = models.CharField(max_length=191)
    provider = models.CharField(max_length=191)
    provider_account_id = models.CharField(max_length=191, db_column="providerAccountId")
    refresh_token = NativeTextField(db_column_type="text", null=True)
    refresh_token_expires_in = models.IntegerField(null=True)
    access_token = NativeTextField(db_column_type="text", null=True)
    expires_at = models.IntegerField(null=True)
    token_type = models.CharField(max_length=191, null=True)
    scope = models.CharField(max_length=191, null=True)
    id_token = NativeTextField(db_column_type="text", null=True)
    session_state = models.CharField(max_length=191, null=True)

    class Meta:
        db_table = "Account"
        constraints = [
            models.UniqueConstraint(fields=["provider", "provider_account_id"], name="Account_provider_providerAccountId_key"),
        ]
        indexes = [
            models.Index(fields=["user"]),
        ]


class Session(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=cuid_str)
    session_token = models.CharField(max_length=191, unique=True, db_column="sessionToken")
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="sessions", db_column="userId", db_index=False)
    expires = UtcDateTimeField(db_column_type="datetime(3)")

    class Meta:
        db_table = "Session"
        indexes = [
            models.Index(fields=["user"]),
        ]


class Tag(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=None)
    name = models.CharField(max_length=191)
    color = models.CharField(max_length=191, default="blue", db_default="blue")
    created_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="datetime(3)", db_column="updatedAt", auto_now=True)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="tags", db_column="projectId", null=True, db_index=False)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "Tag"
        constraints = [
            models.UniqueConstraint(fields=["name", "project"], name="Tag_name_projectId_key"),
        ]
        indexes = [
            models.Index(fields=["project"]),
        ]


class LinkTag(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=cuid_str)
    created_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="datetime(3)", db_column="updatedAt", auto_now=True)
    link = models.ForeignKey("Link", on_delete=models.CASCADE, related_name="tags", db_column="linkId", db_index=False)
    tag = models.ForeignKey("Tag", on_delete=models.CASCADE, related_name="links", db_column="tagId", db_index=False)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "LinkTag"
        constraints = [
            models.UniqueConstraint(fields=["link", "tag"], name="LinkTag_linkId_tagId_key"),
        ]
        indexes = [
            models.Index(fields=["tag"]),
        ]


class Token(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=cuid_str)
    name = models.CharField(max_length=191)
    hashed_key = models.CharField(max_length=191, unique=True, db_column="hashedKey")
    partial_key = models.CharField(max_length=191, db_column="partialKey")
    expires = UtcDateTimeField(db_column_type="datetime(3)", null=True)
    last_used = UtcDateTimeField(db_column_type="datetime(3)", null=True, db_column="lastUsed")
    created_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="datetime(3)", db_column="updatedAt", auto_now=True)
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="tokens", db_column="userId", db_index=False)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "Token"
        indexes = [
            models.Index(fields=["user"]),
        ]


class RestrictedToken(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=cuid_str)
    name = models.CharField(max_length=191)
    hashed_key = models.CharField(max_length=191, unique=True, db_column="hashedKey")
    partial_key = models.CharField(max_length=191, db_column="partialKey")
    scopes = NativeTextField(db_column_type="text", null=True)
    expires = UtcDateTimeField(db_column_type="datetime(3)", null=True)
    last_used = UtcDateTimeField(db_column_type="datetime(3)", null=True, db_column="lastUsed")
    created_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="datetime(3)", db_column="updatedAt", auto_now=True)
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="restricted_tokens", db_column="userId", db_index=False)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="restricted_tokens", db_column="projectId", db_index=False)
    installed_integration = models.ForeignKey("InstalledIntegration", on_delete=models.CASCADE, related_name="access_tokens", db_column="installationId", null=True, db_index=False)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "RestrictedToken"
        indexes = [
            models.Index(fields=["user"]),
            models.Index(fields=["project"]),
            models.Index(fields=["installed_integration"]),
        ]


class VerificationToken(models.Model):
    identifier = models.CharField(max_length=191)
    token = models.CharField(max_length=191, primary_key=True, default=None)
    expires = UtcDateTimeField(db_column_type="datetime(3)")

    class Meta:
        db_table = "VerificationToken"
        constraints = [
            models.UniqueConstraint(fields=["identifier", "token"], name="VerificationToken_identifier_token_key"),
        ]


class EmailVerificationToken(models.Model):
    identifier = models.CharField(max_length=191)
    token = models.CharField(max_length=191, primary_key=True, default=None)
    expires = UtcDateTimeField(db_column_type="datetime(3)")

    class Meta:
        db_table = "EmailVerificationToken"
        constraints = [
            models.UniqueConstraint(fields=["identifier", "token"], name="EmailVerificationToken_identifier_token_key"),
        ]


class PasswordResetToken(models.Model):
    identifier = models.CharField(max_length=191)
    token = models.CharField(max_length=191, primary_key=True, default=None)
    expires = UtcDateTimeField(db_column_type="datetime(3)")

    class Meta:
        db_table = "PasswordResetToken"
        constraints = [
            models.UniqueConstraint(fields=["identifier", "token"], name="PasswordResetToken_identifier_token_key"),
        ]


class UtmTemplate(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=None)
    name = models.CharField(max_length=191)
    utm_source = models.CharField(max_length=255, null=True)
    utm_medium = models.CharField(max_length=255, null=True)
    utm_campaign = models.CharField(max_length=255, null=True)
    utm_term = models.CharField(max_length=255, null=True)
    utm_content = models.CharField(max_length=255, null=True)
    ref = models.CharField(max_length=255, null=True)
    user = models.ForeignKey("User", on_delete=models.SET_NULL, related_name="utm_templates", db_column="userId", null=True, db_index=False)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="utm_templates", db_column="projectId", null=True, db_index=False)
    created_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="datetime(3)", db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "UtmTemplate"
        constraints = [
            models.UniqueConstraint(fields=["project", "name"], name="UtmTemplate_projectId_name_key"),
        ]
        indexes = [
            models.Index(fields=["user"]),
        ]


class Webhook(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=None)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="webhooks", db_column="projectId", db_index=False)
    installed_integration = models.ForeignKey("InstalledIntegration", on_delete=models.CASCADE, related_name="webhooks", db_column="installationId", null=True, db_index=False)
    receiver = models.TextField(choices=WebhookReceiver.choices, default=WebhookReceiver.user, db_default=WebhookReceiver.user)
    name = models.CharField(max_length=191)
    url = models.TextField()
    secret = models.CharField(max_length=191)
    triggers = models.JSONField()
    link_scope = models.TextField(choices=LinkScope.choices, null=True, db_column="linkScope")
    consecutive_failures = models.IntegerField(db_column="consecutiveFailures", default=0, db_default=0)
    last_failed_at = UtcDateTimeField(db_column_type="datetime(3)", null=True, db_column="lastFailedAt")
    disabled_at = UtcDateTimeField(db_column_type="datetime(3)", null=True, db_column="disabledAt")
    created_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="datetime(3)", db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "Webhook"
        indexes = [
            models.Index(fields=["project"]),
            models.Index(fields=["installed_integration"]),
        ]


class LinkWebhook(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=cuid_str)
    link = models.ForeignKey("Link", on_delete=models.CASCADE, related_name="webhooks", db_column="linkId", db_index=False)
    webhook = models.ForeignKey("Webhook", on_delete=models.CASCADE, related_name="links", db_column="webhookId", db_index=False)
    created_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))

    class Meta:
        db_table = "LinkWebhook"
        constraints = [
            models.UniqueConstraint(fields=["link", "webhook"], name="LinkWebhook_linkId_webhookId_key"),
        ]
        indexes = [
            models.Index(fields=["webhook"]),
        ]


class FolderWebhook(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=cuid_str)
    folder = models.ForeignKey("Folder", on_delete=models.CASCADE, related_name="webhooks", db_column="folderId", db_index=False)
    webhook = models.ForeignKey("Webhook", on_delete=models.CASCADE, related_name="folders", db_column="webhookId", db_index=False)
    created_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))

    class Meta:
        db_table = "FolderWebhook"
        constraints = [
            models.UniqueConstraint(fields=["folder", "webhook"], name="FolderWebhook_folderId_webhookId_key"),
        ]
        indexes = [
            models.Index(fields=["webhook"]),
        ]


class Project(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=None)
    name = models.CharField(max_length=191)
    slug = models.CharField(max_length=191, unique=True)
    logo = models.CharField(max_length=191, null=True)
    invite_code = models.CharField(max_length=191, null=True, unique=True, db_column="inviteCode")
    plan = models.CharField(max_length=191, default="free", db_default="free")
    plan_tier = models.IntegerField(db_column="planTier", default=1, db_default=1)
    plan_period = models.TextField(choices=PlanPeriod.choices, null=True, db_column="planPeriod")
    stripe_id = models.CharField(max_length=191, null=True, unique=True, db_column="stripeId")
    billing_cycle_start = models.IntegerField(db_column="billingCycleStart")
    billing_cycle_ends_at = UtcDateTimeField(db_column_type="datetime(3)", null=True, db_column="billingCycleEndsAt")
    trial_ends_at = UtcDateTimeField(db_column_type="datetime(3)", null=True, db_column="trialEndsAt")
    subscription_canceled_at = UtcDateTimeField(db_column_type="datetime(3)", null=True, db_column="subscriptionCanceledAt")
    payment_failed_at = UtcDateTimeField(db_column_type="datetime(3)", null=True, db_column="paymentFailedAt")
    invoice_prefix = models.CharField(max_length=191, null=True, unique=True, db_column="invoicePrefix")
    stripe_connect_id = models.CharField(max_length=191, null=True, db_column="stripeConnectId")
    stripe_connect_mode = models.TextField(choices=StripeConnectMode.choices, null=True, db_column="stripeConnectMode")
    shopify_store_id = models.CharField(max_length=191, null=True, unique=True, db_column="shopifyStoreId")
    total_links = models.IntegerField(db_column="totalLinks", default=0, db_default=0)
    total_clicks = models.IntegerField(db_column="totalClicks", default=0, db_default=0)
    usage = models.IntegerField(default=0, db_default=0)
    usage_limit = models.IntegerField(db_column="usageLimit", default=1000, db_default=1000)
    links_usage = models.IntegerField(db_column="linksUsage", default=0, db_default=0)
    links_limit = models.IntegerField(db_column="linksLimit", default=25, db_default=25)
    domains_limit = models.IntegerField(db_column="domainsLimit", default=3, db_default=3)
    tags_limit = models.IntegerField(db_column="tagsLimit", default=5, db_default=5)
    folders_usage = models.IntegerField(db_column="foldersUsage", default=0, db_default=0)
    folders_limit = models.IntegerField(db_column="foldersLimit", default=0, db_default=0)
    users_limit = models.IntegerField(db_column="usersLimit", default=1, db_default=1)
    ai_usage = models.IntegerField(db_column="aiUsage", default=0, db_default=0)
    ai_limit = models.IntegerField(db_column="aiLimit", default=10, db_default=10)
    store = models.JSONField(null=True)
    site_visit_tracking_settings = models.JSONField(null=True, db_column="siteVisitTrackingSettings")
    allowed_hostnames = models.JSONField(null=True, db_column="allowedHostnames")
    publishable_key = models.CharField(max_length=191, null=True, unique=True, db_column="publishableKey")
    conversion_enabled = models.BooleanField(db_column="conversionEnabled", default=False, db_default=False)
    webhook_enabled = models.BooleanField(db_column="webhookEnabled", default=False, db_default=False)
    dot_link_claimed = models.BooleanField(db_column="dotLinkClaimed", default=False, db_default=False)
    sso_email_domain = models.CharField(max_length=191, null=True, unique=True, db_column="ssoEmailDomain")
    sso_enforced_at = UtcDateTimeField(db_column_type="datetime(3)", null=True, db_column="ssoEnforcedAt")
    created_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="datetime(3)", db_column="updatedAt", auto_now=True)
    usage_last_checked = UtcDateTimeField(db_column_type="datetime(3)", db_column="usageLastChecked", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))
    disabled_at = UtcDateTimeField(db_column_type="datetime(3)", null=True, db_column="disabledAt")
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "Project"
        constraints = [
            models.UniqueConstraint(fields=["stripe_connect_id", "stripe_connect_mode"], name="Project_stripeConnectId_stripeConnectMode_key"),
        ]
        indexes = [
            models.Index(fields=["usage_last_checked"]),
            models.Index(fields=["trial_ends_at"]),
        ]


class ProjectInvite(models.Model):
    pk = models.CompositePrimaryKey("email", "project_id")
    email = models.CharField(max_length=191)
    expires = UtcDateTimeField(db_column_type="datetime(3)")
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="invites", db_column="projectId", db_index=False)
    role = models.TextField(choices=WorkspaceRole.choices, default=WorkspaceRole.member, db_default=WorkspaceRole.member)
    created_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))

    class Meta:
        db_table = "ProjectInvite"
        constraints = [
            models.UniqueConstraint(fields=["email", "project"], name="ProjectInvite_email_projectId_key"),
        ]
        indexes = [
            models.Index(fields=["project"]),
        ]


class ProjectUsers(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=cuid_str)
    role = models.TextField(choices=WorkspaceRole.choices, default=WorkspaceRole.member, db_default=WorkspaceRole.member)
    user = models.ForeignKey("User", on_delete=models.CASCADE, related_name="projects", db_column="userId", db_index=False)
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="users", db_column="projectId", db_index=False)
    workspace_preferences = models.JSONField(null=True, db_column="workspacePreferences")
    default_folder_id = models.CharField(max_length=191, null=True, db_column="defaultFolderId")
    created_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))
    updated_at = UtcAutoNowDateTimeField(db_column_type="datetime(3)", db_column="updatedAt", auto_now=True)
    objects = AutoNowQuerySet.as_manager()

    class Meta:
        db_table = "ProjectUsers"
        constraints = [
            models.UniqueConstraint(fields=["user", "project"], name="ProjectUsers_userId_projectId_key"),
        ]
        indexes = [
            models.Index(fields=["project"]),
        ]


class SentEmail(models.Model):
    id = models.CharField(max_length=191, primary_key=True, default=cuid_str)
    type = models.CharField(max_length=191)
    created_at = UtcDateTimeField(db_column_type="datetime(3)", db_column="createdAt", default=now_milliseconds, db_default=RawSQL("CURRENT_TIMESTAMP(3)", []))
    project = models.ForeignKey("Project", on_delete=models.CASCADE, related_name="sent_emails", db_column="projectId", null=True, db_index=False)

    class Meta:
        db_table = "SentEmail"
        indexes = [
            models.Index(fields=["project"]),
        ]
