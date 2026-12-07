use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

/// Better Auth (ENG-1054) two-factor secrets. Supersedes the legacy User.twoFactorSecret /
/// User.backupCodes columns (kept until cutover). `secret` and `backupCodes` are encrypted
/// at rest by Better Auth using BETTER_AUTH_SECRET.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "TwoFactor")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_type = "Text")]
    pub secret: String,
    #[sea_orm(column_name = "backupCodes", column_type = "Text")]
    pub backup_codes: String,
    #[sea_orm(unique)]
    #[sea_orm(column_name = "userId", column_type = "Text")]
    pub user_id: String,
    #[sea_orm(default_value = true)]
    pub verified: bool,
    /// Better Auth 1.6.23+ two-factor brute-force lockout: consecutive failed verification attempts.
    #[sea_orm(column_name = "failedVerificationCount", default_value = 0)]
    pub failed_verification_count: i32,
    /// Better Auth 1.6.23+ two-factor brute-force lockout: set once failedVerificationCount trips the limit.
    #[sea_orm(column_name = "lockedUntil", column_type = "custom(\"timestamp(3)\")")]
    pub locked_until: Option<DateTime>,
    /// Formbricks (ENG-7599, ADR 0065): the TOTP time step (Unix time / 30 s) of the last authenticator code
    /// accepted, claimed in the verify hook so the same code can't be used twice. Not a Better Auth field.
    #[sea_orm(column_name = "lastAcceptedStep")]
    pub last_accepted_step: Option<i32>,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::user::Entity",
        from = "Column::UserId",
        to = "super::user::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "TwoFactor_userId_fkey"
    )]
    User,
}

impl Related<super::user::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::User.def()
    }
}

impl ActiveModelBehavior for ActiveModel {}
