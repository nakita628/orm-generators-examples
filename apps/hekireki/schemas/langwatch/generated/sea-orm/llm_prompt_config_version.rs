use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "LlmPromptConfigVersion")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    pub version: i32,
    #[sea_orm(column_name = "commitMessage", column_type = "Text")]
    pub commit_message: Option<String>,
    #[sea_orm(column_name = "authorId", column_type = "Text")]
    pub author_id: Option<String>,
    #[sea_orm(column_name = "configId", column_type = "Text")]
    pub config_id: String,
    #[sea_orm(column_name = "config", column_type = "JsonBinary")]
    pub config_data: Json,
    #[sea_orm(column_name = "schemaVersion", column_type = "Text")]
    pub schema_version: String,
    #[sea_orm(
        column_name = "runtimeParameters",
        column_type = "JsonBinary",
        default_value = "{}"
    )]
    pub runtime_parameters: Json,
    #[sea_orm(
        column_name = "createdAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
    #[sea_orm(column_name = "projectId", column_type = "Text")]
    pub project_id: String,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::user::Entity",
        from = "Column::AuthorId",
        to = "super::user::Column::Id",
        on_update = "Cascade",
        on_delete = "SetNull",
        fk_name = "LlmPromptConfigVersion_authorId_fkey"
    )]
    Author,
    #[sea_orm(
        belongs_to = "super::llm_prompt_config::Entity",
        from = "Column::ConfigId",
        to = "super::llm_prompt_config::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "LlmPromptConfigVersion_configId_fkey"
    )]
    Config,
    #[sea_orm(has_many = "super::prompt_tag_assignment::Entity")]
    VersionTags,
}

impl Related<super::user::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Author.def()
    }
}

impl Related<super::llm_prompt_config::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Config.def()
    }
}

impl Related<super::prompt_tag_assignment::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::VersionTags.def()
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
        Ok(self)
    }
}
