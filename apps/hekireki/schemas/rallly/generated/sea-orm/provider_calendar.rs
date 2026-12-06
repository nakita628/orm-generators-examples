use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "provider_calendars")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_type = "Text")]
    pub calendar_connection_id: String,
    #[sea_orm(column_type = "Text")]
    pub provider_calendar_id: String,
    #[sea_orm(column_type = "Text")]
    pub name: String,
    #[sea_orm(column_name = "primary", default_value = false)]
    pub is_primary: bool,
    #[sea_orm(column_type = "Text")]
    pub time_zone: Option<String>,
    #[sea_orm(column_name = "selected", default_value = false)]
    pub is_selected: bool,
    #[sea_orm(column_name = "deleted", default_value = false)]
    pub is_deleted: bool,
    #[sea_orm(column_name = "writable", default_value = false)]
    pub is_writable: bool,
    #[sea_orm(column_type = "JsonBinary")]
    pub provider_data: Option<Json>,
    #[sea_orm(
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub last_synced_at: DateTime,
    #[sea_orm(
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
    #[sea_orm(column_type = "custom(\"timestamp(3)\")")]
    pub updated_at: DateTime,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::calendar_connection::Entity",
        from = "Column::CalendarConnectionId",
        to = "super::calendar_connection::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "provider_calendars_calendar_connection_id_fkey"
    )]
    CalendarConnection,
    #[sea_orm(has_many = "super::user::Entity")]
    UserDefaultDestination,
}

impl Related<super::calendar_connection::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::CalendarConnection.def()
    }
}

impl Related<super::user::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::UserDefaultDestination.def()
    }
}

#[async_trait::async_trait]
impl ActiveModelBehavior for ActiveModel {
    async fn before_save<C>(mut self, _db: &C, insert: bool) -> Result<Self, DbErr>
    where
        C: ConnectionTrait,
    {
        let now = chrono::Utc::now().trunc_subsecs(3);
        if insert && self.last_synced_at.is_not_set() {
            self.last_synced_at = Set(now.naive_utc());
        }
        if insert && self.created_at.is_not_set() {
            self.created_at = Set(now.naive_utc());
        }
        if !self.updated_at.is_set() {
            self.updated_at = Set(now.naive_utc());
        }
        Ok(self)
    }
}
