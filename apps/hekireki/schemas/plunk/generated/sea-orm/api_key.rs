use super::api_key_format::ApiKeyFormat;
use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// A secret API key. Only the sha256 of the key is stored; the key itself is shown once. Rows are
/// never deleted: revoked keys keep who revoked them and why, and requests and emails point here.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "api_keys")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "projectId", column_type = "Text")]
    pub project_id: String,
    #[sea_orm(column_type = "Text")]
    pub name: String,
    #[sea_orm(unique)]
    #[sea_orm(column_type = "Text")]
    pub hash: String,
    #[sea_orm(column_name = "lastFour", column_type = "Text")]
    pub last_four: String,
    pub format: ApiKeyFormat,
    /// fullAccess ignores `permissions` and includes future resources. Otherwise `permissions` maps
    /// resource -> "read" | "write"; a missing resource means no access.
    #[sea_orm(column_name = "fullAccess", default_value = true)]
    pub full_access: bool,
    #[sea_orm(column_type = "JsonBinary", default_value = "{}")]
    pub permissions: Json,
    /// A separate flag so deleting the last allowed domain blocks the key instead of opening it up
    #[sea_orm(column_name = "domainRestricted", default_value = false)]
    pub domain_restricted: bool,
    #[sea_orm(column_name = "expiresAt", column_type = "custom(\"timestamp(3)\")")]
    pub expires_at: Option<DateTime>,
    #[sea_orm(
        column_name = "expiryWarnedAt",
        column_type = "custom(\"timestamp(3)\")"
    )]
    pub expiry_warned_at: Option<DateTime>,
    #[sea_orm(
        column_name = "createdAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
    #[sea_orm(column_name = "createdById", column_type = "Text")]
    pub created_by_id: Option<String>,
    #[sea_orm(column_name = "createdByEmail", column_type = "Text")]
    pub created_by_email: Option<String>,
    #[sea_orm(column_name = "lastUsedAt", column_type = "custom(\"timestamp(3)\")")]
    pub last_used_at: Option<DateTime>,
    #[sea_orm(column_name = "revokedAt", column_type = "custom(\"timestamp(3)\")")]
    pub revoked_at: Option<DateTime>,
    #[sea_orm(column_name = "revokedById", column_type = "Text")]
    pub revoked_by_id: Option<String>,
    #[sea_orm(column_name = "revokedByEmail", column_type = "Text")]
    pub revoked_by_email: Option<String>,
    #[sea_orm(column_name = "revokeReason", column_type = "Text")]
    pub revoke_reason: Option<String>,
    /// Set on the old key when it is rolled
    #[sea_orm(unique)]
    #[sea_orm(column_name = "replacedById", column_type = "Text")]
    pub replaced_by_id: Option<String>,
    #[sea_orm(column_name = "updatedAt", column_type = "custom(\"timestamp(3)\")")]
    pub updated_at: DateTime,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::project::Entity",
        from = "Column::ProjectId",
        to = "super::project::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "api_keys_projectId_fkey"
    )]
    Project,
    #[sea_orm(
        belongs_to = "super::user::Entity",
        from = "Column::CreatedById",
        to = "super::user::Column::Id",
        on_update = "Cascade",
        on_delete = "SetNull",
        fk_name = "api_keys_createdById_fkey"
    )]
    CreatedBy,
    #[sea_orm(
        belongs_to = "super::user::Entity",
        from = "Column::RevokedById",
        to = "super::user::Column::Id",
        on_update = "Cascade",
        on_delete = "SetNull",
        fk_name = "api_keys_revokedById_fkey"
    )]
    RevokedBy,
    #[sea_orm(
        belongs_to = "super::api_key::Entity",
        from = "Column::ReplacedById",
        to = "super::api_key::Column::Id",
        on_update = "Cascade",
        on_delete = "SetNull",
        fk_name = "api_keys_replacedById_fkey"
    )]
    ReplacedBy,
    #[sea_orm(has_many = "super::api_key_domain::Entity")]
    Domains,
    #[sea_orm(
        has_one = "super::api_key::Entity",
        from = "Column::Id",
        to = "super::api_key::Column::ReplacedById"
    )]
    Replaces,
}

impl Related<super::project::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Project.def()
    }
}

impl Related<super::user::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::CreatedBy.def()
    }
}

impl Related<super::api_key::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::ReplacedBy.def()
    }
}

impl Related<super::api_key_domain::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Domains.def()
    }
}

#[async_trait::async_trait]
impl ActiveModelBehavior for ActiveModel {
    fn new() -> Self {
        Self {
            id: Set(uuid::Uuid::new_v4().to_string()),
            ..ActiveModelTrait::default()
        }
    }

    async fn before_save<C>(mut self, _db: &C, insert: bool) -> Result<Self, DbErr>
    where
        C: ConnectionTrait,
    {
        let now = chrono::Utc::now().trunc_subsecs(3);
        if insert && self.created_at.is_not_set() {
            self.created_at = Set(now.naive_utc());
        }
        if !self.updated_at.is_set() {
            self.updated_at = Set(now.naive_utc());
        }
        Ok(self)
    }
}
