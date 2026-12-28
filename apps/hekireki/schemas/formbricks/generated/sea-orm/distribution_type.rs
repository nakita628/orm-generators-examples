use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

/// The kinds of distribution (`GLOSSARY.md`, "Distribution"). Only a `link` holds survey invites (ADR 0116).
#[derive(Debug, Clone, PartialEq, Eq, EnumIter, DeriveActiveEnum, Serialize, Deserialize)]
#[sea_orm(rs_type = "String", db_type = "Enum", enum_name = "DistributionType")]
pub enum DistributionType {
    #[sea_orm(string_value = "link")]
    Link,
    #[sea_orm(string_value = "qr_code")]
    QrCode,
    #[sea_orm(string_value = "social_post")]
    SocialPost,
    #[sea_orm(string_value = "website_embed")]
    WebsiteEmbed,
    #[sea_orm(string_value = "email_embed")]
    EmailEmbed,
}
