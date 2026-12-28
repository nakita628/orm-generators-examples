use super::alert_type::AlertType;
use super::trigger_action::TriggerAction;
use super::trigger_kind::TriggerKind;
use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "Trigger")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_type = "Text")]
    pub name: String,
    #[sea_orm(column_name = "projectId", column_type = "Text")]
    pub project_id: String,
    pub action: TriggerAction,
    #[sea_orm(column_name = "triggerKind", default_value = "AUTOMATION")]
    pub trigger_kind: TriggerKind,
    #[sea_orm(column_name = "actionParams", column_type = "JsonBinary")]
    pub action_params: Json,
    #[sea_orm(column_type = "JsonBinary")]
    pub filters: Json,
    #[sea_orm(column_name = "filterQuery", column_type = "Text")]
    pub filter_query: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub query: Option<String>,
    #[sea_orm(column_name = "matchPlan", column_type = "JsonBinary")]
    pub match_plan: Option<Json>,
    #[sea_orm(column_name = "monitorId", column_type = "Text")]
    pub monitor_id: Option<String>,
    #[sea_orm(column_name = "queryMigration", column_type = "JsonBinary")]
    pub query_migration: Option<Json>,
    #[sea_orm(column_name = "lastRunAt", default_value = 0)]
    pub last_run_at: f64,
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
    #[sea_orm(default_value = true)]
    pub active: bool,
    #[sea_orm(column_name = "pausedReason", column_type = "Text")]
    pub paused_reason: Option<String>,
    #[sea_orm(column_name = "pausedAt", column_type = "custom(\"timestamptz(3)\")")]
    pub paused_at: Option<DateTimeWithTimeZone>,
    #[sea_orm(
        column_name = "queryRefusedAt",
        column_type = "custom(\"timestamptz(3)\")"
    )]
    pub query_refused_at: Option<DateTimeWithTimeZone>,
    #[sea_orm(column_name = "savedById", column_type = "Text")]
    pub saved_by_id: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub message: Option<String>,
    #[sea_orm(default_value = false)]
    pub deleted: bool,
    #[sea_orm(column_name = "alertType")]
    pub alert_type: Option<AlertType>,
    #[sea_orm(column_name = "slackTemplateType", column_type = "Text")]
    pub slack_template_type: Option<String>,
    #[sea_orm(column_name = "slackTemplate", column_type = "Text")]
    pub slack_template: Option<String>,
    #[sea_orm(column_name = "emailSubjectTemplate", column_type = "Text")]
    pub email_subject_template: Option<String>,
    #[sea_orm(column_name = "emailBodyTemplate", column_type = "Text")]
    pub email_body_template: Option<String>,
    #[sea_orm(
        column_name = "notificationCadence",
        column_type = "Text",
        default_value = "immediate"
    )]
    pub notification_cadence: String,
    #[sea_orm(column_name = "traceDebounceMs", default_value = 30000)]
    pub trace_debounce_ms: i32,
    #[sea_orm(unique)]
    #[sea_orm(column_name = "customGraphId", column_type = "Text")]
    pub custom_graph_id: Option<String>,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::project::Entity",
        from = "Column::ProjectId",
        to = "super::project::Column::Id",
        on_update = "Cascade",
        on_delete = "Restrict",
        fk_name = "Trigger_projectId_fkey"
    )]
    Project,
    #[sea_orm(
        belongs_to = "super::custom_graph::Entity",
        from = "Column::CustomGraphId",
        to = "super::custom_graph::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "Trigger_customGraphId_fkey"
    )]
    CustomGraph,
    #[sea_orm(has_many = "super::trigger_sent::Entity")]
    TriggerSent,
    #[sea_orm(has_many = "super::webhook_endpoint_delivery::Entity")]
    WebhookDeliveries,
    #[sea_orm(has_one = "super::trigger_latest_evaluation::Entity")]
    LatestEvaluation,
}

impl Related<super::project::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Project.def()
    }
}

impl Related<super::custom_graph::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::CustomGraph.def()
    }
}

impl Related<super::trigger_sent::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::TriggerSent.def()
    }
}

impl Related<super::webhook_endpoint_delivery::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::WebhookDeliveries.def()
    }
}

impl Related<super::trigger_latest_evaluation::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::LatestEvaluation.def()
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
