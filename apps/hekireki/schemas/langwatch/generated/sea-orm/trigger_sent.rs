use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "TriggerSent")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "triggerId", column_type = "Text")]
    pub trigger_id: String,
    #[sea_orm(column_name = "traceId", column_type = "Text")]
    pub trace_id: Option<String>,
    #[sea_orm(column_name = "customGraphId", column_type = "Text")]
    pub custom_graph_id: Option<String>,
    #[sea_orm(column_name = "projectId", column_type = "Text")]
    pub project_id: String,
    #[sea_orm(column_name = "resolvedAt", column_type = "custom(\"timestamp(3)\")")]
    pub resolved_at: Option<DateTime>,
    #[sea_orm(unique)]
    #[sea_orm(column_name = "openIncidentKey", column_type = "Text")]
    pub open_incident_key: Option<String>,
    #[sea_orm(column_name = "groupKey", column_type = "Text")]
    pub group_key: Option<String>,
    #[sea_orm(
        column_name = "sendPendingAt",
        column_type = "custom(\"timestamp(3)\")"
    )]
    pub send_pending_at: Option<DateTime>,
    #[sea_orm(
        column_name = "createdAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
    #[sea_orm(
        column_name = "updatedAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub updated_at: DateTime,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::custom_graph::Entity",
        from = "Column::CustomGraphId",
        to = "super::custom_graph::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "TriggerSent_customGraphId_fkey"
    )]
    CustomGraph,
    #[sea_orm(
        belongs_to = "super::project::Entity",
        from = "Column::ProjectId",
        to = "super::project::Column::Id",
        on_update = "Cascade",
        on_delete = "Restrict",
        fk_name = "TriggerSent_projectId_fkey"
    )]
    Project,
    #[sea_orm(
        belongs_to = "super::trigger::Entity",
        from = "Column::TriggerId",
        to = "super::trigger::Column::Id",
        on_update = "Cascade",
        on_delete = "Restrict",
        fk_name = "TriggerSent_triggerId_fkey"
    )]
    Trigger,
}

impl Related<super::custom_graph::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::CustomGraph.def()
    }
}

impl Related<super::project::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Project.def()
    }
}

impl Related<super::trigger::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Trigger.def()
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
