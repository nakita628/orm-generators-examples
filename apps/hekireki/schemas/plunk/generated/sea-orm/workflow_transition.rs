use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "workflow_transitions")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "fromStepId", column_type = "Text")]
    pub from_step_id: String,
    #[sea_orm(column_name = "toStepId", column_type = "Text")]
    pub to_step_id: String,
    #[sea_orm(column_type = "JsonBinary")]
    pub condition: Option<Json>,
    #[sea_orm(default_value = 0)]
    pub priority: i32,
    #[sea_orm(
        column_name = "createdAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
    #[sea_orm(column_name = "updatedAt", column_type = "custom(\"timestamp(3)\")")]
    pub updated_at: DateTime,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::workflow_step::Entity",
        from = "Column::FromStepId",
        to = "super::workflow_step::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "workflow_transitions_fromStepId_fkey"
    )]
    FromStep,
    #[sea_orm(
        belongs_to = "super::workflow_step::Entity",
        from = "Column::ToStepId",
        to = "super::workflow_step::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "workflow_transitions_toStepId_fkey"
    )]
    ToStep,
}

impl Related<super::workflow_step::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::FromStep.def()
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
