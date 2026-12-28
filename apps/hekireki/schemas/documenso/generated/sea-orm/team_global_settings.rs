use super::document_visibility::DocumentVisibility;
use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

/// @zod.import(["import { ZDocumentEmailSettingsSchema } from '@documenso/lib/types/document-email';", "import { ZDefaultRecipientsSchema } from '@documenso/lib/types/default-recipients';", "import { ZEnvelopeExpirationPeriod as ZEnvelopeExpirationPeriodSchema } from '@documenso/lib/constants/envelope-expiration';", "import { ZEnvelopeReminderSettings as ZEnvelopeReminderSettingsSchema } from '@documenso/lib/constants/envelope-reminder';", "import { ZCssVarsSchema } from '@documenso/lib/types/css-vars';"])
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "TeamGlobalSettings")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "documentVisibility")]
    pub document_visibility: Option<DocumentVisibility>,
    #[sea_orm(column_name = "documentLanguage", column_type = "Text")]
    pub document_language: Option<String>,
    #[sea_orm(column_name = "documentTimezone", column_type = "Text")]
    pub document_timezone: Option<String>,
    #[sea_orm(column_name = "documentDateFormat", column_type = "Text")]
    pub document_date_format: Option<String>,
    #[sea_orm(column_name = "delegateDocumentOwnership")]
    pub delegate_document_ownership: Option<bool>,
    #[sea_orm(column_name = "allowDocumentRejection")]
    pub allow_document_rejection: Option<bool>,
    #[sea_orm(column_name = "includeSenderDetails")]
    pub include_sender_details: Option<bool>,
    #[sea_orm(column_name = "includeSigningCertificate")]
    pub include_signing_certificate: Option<bool>,
    #[sea_orm(column_name = "includeAuditLog")]
    pub include_audit_log: Option<bool>,
    #[sea_orm(column_name = "typedSignatureEnabled")]
    pub typed_signature_enabled: Option<bool>,
    #[sea_orm(column_name = "uploadSignatureEnabled")]
    pub upload_signature_enabled: Option<bool>,
    #[sea_orm(column_name = "drawSignatureEnabled")]
    pub draw_signature_enabled: Option<bool>,
    /// [DefaultRecipient[]] @zod.custom.use(ZDefaultRecipientsSchema)
    #[sea_orm(column_name = "defaultRecipients", column_type = "JsonBinary")]
    pub default_recipients: Option<Json>,
    #[sea_orm(column_name = "emailId", column_type = "Text")]
    pub email_id: Option<String>,
    #[sea_orm(column_name = "emailReplyTo", column_type = "Text")]
    pub email_reply_to: Option<String>,
    /// [DocumentEmailSettingsNullable] @zod.custom.use(ZDocumentEmailSettingsSchema)
    #[sea_orm(column_name = "emailDocumentSettings", column_type = "JsonBinary")]
    pub email_document_settings: Option<Json>,
    #[sea_orm(column_name = "brandingEnabled")]
    pub branding_enabled: Option<bool>,
    #[sea_orm(column_name = "brandingLogo", column_type = "Text")]
    pub branding_logo: Option<String>,
    #[sea_orm(column_name = "brandingUrl", column_type = "Text")]
    pub branding_url: Option<String>,
    #[sea_orm(column_name = "brandingCompanyDetails", column_type = "Text")]
    pub branding_company_details: Option<String>,
    /// [TCssVarsSchema] @zod.custom.use(ZCssVarsSchema)
    #[sea_orm(column_name = "brandingColors", column_type = "JsonBinary")]
    pub branding_colors: Option<Json>,
    #[sea_orm(column_name = "brandingCss", column_type = "Text")]
    pub branding_css: Option<String>,
    /// [EnvelopeExpirationPeriod] @zod.custom.use(ZEnvelopeExpirationPeriodSchema)
    #[sea_orm(column_name = "envelopeExpirationPeriod", column_type = "JsonBinary")]
    pub envelope_expiration_period: Option<Json>,
    /// [EnvelopeReminderSettings] @zod.custom.use(ZEnvelopeReminderSettingsSchema)
    #[sea_orm(column_name = "reminderSettings", column_type = "JsonBinary")]
    pub reminder_settings: Option<Json>,
    #[sea_orm(column_name = "aiFeaturesEnabled")]
    pub ai_features_enabled: Option<bool>,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::organisation_email::Entity",
        from = "Column::EmailId",
        to = "super::organisation_email::Column::Id",
        on_update = "Cascade",
        on_delete = "SetNull",
        fk_name = "TeamGlobalSettings_emailId_fkey"
    )]
    Email,
    #[sea_orm(has_one = "super::team::Entity")]
    Team,
}

impl Related<super::organisation_email::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Email.def()
    }
}

impl Related<super::team::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Team.def()
    }
}

impl ActiveModelBehavior for ActiveModel {}
