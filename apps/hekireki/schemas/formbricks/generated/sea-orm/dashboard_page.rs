use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// A Dashboard page (ENG-7467): a tab of a dashboard. Every dashboard has at least one. A page can be
/// limited to selected teams; with no limit it is open to everyone who can open its dashboard. Limits
/// bind Dashboard Viewers only and are enforced in SpiceDB (ADR-0060).
///
/// @property order - Sort key of the tab, ascending
/// @property teamLimited - Whether the page is limited to its `teamLimits` teams. Stays true when the
/// page is limited to no team, as when its last limited team is deleted: such a
/// page is open to no Dashboard Viewer, never reopened to all of them.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "DashboardPage")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
    #[sea_orm(column_type = "custom(\"timestamp(3)\")")]
    pub updated_at: DateTime,
    #[sea_orm(column_name = "dashboardId", column_type = "Text")]
    pub dashboard_id: String,
    #[sea_orm(column_type = "Text")]
    pub name: String,
    #[sea_orm(default_value = 0)]
    pub order: i32,
    #[sea_orm(column_name = "teamLimited", default_value = false)]
    pub team_limited: bool,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::dashboard::Entity",
        from = "Column::DashboardId",
        to = "super::dashboard::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "DashboardPage_dashboardId_fkey"
    )]
    Dashboard,
    #[sea_orm(has_many = "super::dashboard_widget::Entity")]
    Widgets,
    #[sea_orm(has_many = "super::dashboard_page_team::Entity")]
    TeamLimits,
}

impl Related<super::dashboard::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Dashboard.def()
    }
}

impl Related<super::dashboard_widget::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Widgets.def()
    }
}

impl Related<super::dashboard_page_team::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::TeamLimits.def()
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
