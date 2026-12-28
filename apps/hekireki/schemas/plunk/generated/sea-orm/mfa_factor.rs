use super::mfa_factor_type::MfaFactorType;
use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// A second factor a user signs in with. Kept off the User row because UserService caches whole
/// users in Redis, and secrets must not be copied there. One row per factor: at most one
/// authenticator app, and any number of passkeys.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "mfa_factors")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "userId", column_type = "Text")]
    pub user_id: String,
    pub r#type: MfaFactorType,
    #[sea_orm(column_type = "Text")]
    pub secret: Option<String>,
    #[sea_orm(column_name = "lastUsedStep")]
    pub last_used_step: Option<i32>,
    #[sea_orm(unique)]
    #[sea_orm(column_name = "credentialId", column_type = "Text")]
    pub credential_id: Option<String>,
    #[sea_orm(column_name = "publicKey")]
    pub public_key: Option<Vec<u8>>,
    pub counter: Option<i64>,
    #[sea_orm(column_type = "Array(RcOrArc::new(ColumnType::Text))")]
    pub transports: Vec<String>,
    #[sea_orm(column_type = "Text")]
    pub name: Option<String>,
    #[sea_orm(column_name = "verifiedAt", column_type = "custom(\"timestamp(3)\")")]
    pub verified_at: Option<DateTime>,
    #[sea_orm(column_name = "lastUsedAt", column_type = "custom(\"timestamp(3)\")")]
    pub last_used_at: Option<DateTime>,
    #[sea_orm(
        column_name = "createdAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::user::Entity",
        from = "Column::UserId",
        to = "super::user::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "mfa_factors_userId_fkey"
    )]
    User,
}

impl Related<super::user::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::User.def()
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
        Ok(self)
    }
}
