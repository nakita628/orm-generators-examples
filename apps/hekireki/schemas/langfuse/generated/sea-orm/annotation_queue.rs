use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "annotation_queues")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_type = "Text")]
    pub name: String,
    #[sea_orm(column_type = "Text")]
    pub description: Option<String>,
    #[sea_orm(column_type = "Array(RcOrArc::new(ColumnType::Text))")]
    pub score_config_ids: Vec<String>,
    #[sea_orm(column_type = "Text")]
    pub session_view_id: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub project_id: String,
    #[sea_orm(
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
    #[sea_orm(
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub updated_at: DateTime,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::session_view::Entity",
        from = "(Column::ProjectId, Column::SessionViewId)",
        to = "(super::session_view::Column::ProjectId, super::session_view::Column::Id)",
        on_update = "Cascade",
        on_delete = "NoAction",
        fk_name = "annotation_queues_project_id_session_view_id_fkey"
    )]
    SessionView,
    #[sea_orm(
        belongs_to = "super::project::Entity",
        from = "Column::ProjectId",
        to = "super::project::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "annotation_queues_project_id_fkey"
    )]
    Project,
    #[sea_orm(has_many = "super::annotation_queue_item::Entity")]
    AnnotationQueueItem,
    #[sea_orm(has_many = "super::annotation_queue_assignment::Entity")]
    AnnotationQueueAssignment,
}

impl Related<super::session_view::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::SessionView.def()
    }
}

impl Related<super::project::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Project.def()
    }
}

impl Related<super::annotation_queue_item::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::AnnotationQueueItem.def()
    }
}

impl Related<super::annotation_queue_assignment::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::AnnotationQueueAssignment.def()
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
