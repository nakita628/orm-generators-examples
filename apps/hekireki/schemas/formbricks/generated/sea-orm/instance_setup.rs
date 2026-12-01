use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// Singleton row recording that the instance's initial setup has happened (ENG-7313).
///
/// "Fresh instance" used to be derived from `user.count() === 0`, which re-arms the unauthenticated
/// administrator sign-up whenever the last user deletes their account. Once this row exists the
/// instance is never fresh again, whatever the user count. The fixed `id` is what keeps it a
/// singleton: a second insert collides on the primary key.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "InstanceSetup")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(
        column_name = "completedAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub completed_at: DateTime,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {}

#[async_trait::async_trait]
impl ActiveModelBehavior for ActiveModel {
    async fn before_save<C>(mut self, _db: &C, insert: bool) -> Result<Self, DbErr>
    where
        C: ConnectionTrait,
    {
        let now = chrono::Utc::now().trunc_subsecs(3);
        if insert && self.completed_at.is_not_set() {
            self.completed_at = Set(now.naive_utc());
        }
        Ok(self)
    }
}
