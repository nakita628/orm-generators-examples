use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// A survey's one preview link (`GLOSSARY.md`, "Preview link"; ADR 0120). The row is made the first time the
/// link is turned on; a survey without one has its link off. A table of its own, so no read, copy or export
/// of a survey carries the token.
///
/// @property enabled - Whether the link is on. Turning it off keeps the token for the next time
/// @property tokenHash - SHA-256 of the token, what an open finds the survey by
/// @property tokenEncrypted - the token encrypted with ENCRYPTION_KEY, so the same link can be returned again
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "SurveyPreviewLink")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_name = "surveyId", column_type = "Text")]
    pub survey_id: String,
    #[sea_orm(
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
    #[sea_orm(column_type = "custom(\"timestamp(3)\")")]
    pub updated_at: DateTime,
    pub enabled: bool,
    #[sea_orm(unique)]
    #[sea_orm(column_name = "tokenHash", column_type = "Text")]
    pub token_hash: String,
    #[sea_orm(column_name = "tokenEncrypted", column_type = "Text")]
    pub token_encrypted: String,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::survey::Entity",
        from = "Column::SurveyId",
        to = "super::survey::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "SurveyPreviewLink_surveyId_fkey"
    )]
    Survey,
}

impl Related<super::survey::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Survey.def()
    }
}

#[async_trait::async_trait]
impl ActiveModelBehavior for ActiveModel {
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
