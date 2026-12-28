use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "LiteLLM_ArtifactCommentTable")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub artifact_id: String,
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub comment_id: String,
    #[sea_orm(column_type = "Text")]
    pub user_id: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub parent_id: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub body: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub content_hash: Option<String>,
    pub quote_start: Option<i32>,
    pub quote_end: Option<i32>,
    #[sea_orm(column_type = "Text")]
    pub quote: Option<String>,
    #[sea_orm(default_value = false)]
    pub resolved: bool,
    #[sea_orm(
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::lite_llm_artifact_table::Entity",
        from = "Column::ArtifactId",
        to = "super::lite_llm_artifact_table::Column::ArtifactId",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "LiteLLM_ArtifactCommentTable_artifact_id_fkey"
    )]
    Artifact,
    #[sea_orm(
        belongs_to = "super::lite_llm_user_table::Entity",
        from = "Column::UserId",
        to = "super::lite_llm_user_table::Column::UserId",
        on_update = "Cascade",
        on_delete = "SetNull",
        fk_name = "LiteLLM_ArtifactCommentTable_user_id_fkey"
    )]
    Author,
    #[sea_orm(
        belongs_to = "super::lite_llm_artifact_comment_table::Entity",
        from = "(Column::ArtifactId, Column::ParentId)",
        to = "(super::lite_llm_artifact_comment_table::Column::ArtifactId, super::lite_llm_artifact_comment_table::Column::CommentId)",
        on_update = "NoAction",
        on_delete = "NoAction",
        fk_name = "LiteLLM_ArtifactCommentTable_artifact_id_parent_id_fkey"
    )]
    Parent,
    #[sea_orm(
        has_many = "super::lite_llm_artifact_comment_table::Entity",
        from = "Column::ArtifactId",
        to = "super::lite_llm_artifact_comment_table::Column::ArtifactId"
    )]
    Replies,
}

impl Related<super::lite_llm_artifact_table::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Artifact.def()
    }
}

impl Related<super::lite_llm_user_table::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Author.def()
    }
}

impl Related<super::lite_llm_artifact_comment_table::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Parent.def()
    }
}

#[async_trait::async_trait]
impl ActiveModelBehavior for ActiveModel {
    fn new() -> Self {
        Self {
            comment_id: Set(uuid::Uuid::new_v4().to_string()),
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
