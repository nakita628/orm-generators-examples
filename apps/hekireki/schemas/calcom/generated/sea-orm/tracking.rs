use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "Tracking")]
pub struct Model {
    #[sea_orm(primary_key)]
    pub id: i32,
    #[sea_orm(unique)]
    #[sea_orm(column_name = "bookingId")]
    pub booking_id: i32,
    #[sea_orm(column_type = "Text")]
    pub utm_source: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub utm_medium: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub utm_campaign: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub utm_term: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub utm_content: Option<String>,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::booking::Entity",
        from = "Column::BookingId",
        to = "super::booking::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "Tracking_bookingId_fkey"
    )]
    Booking,
}

impl Related<super::booking::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Booking.def()
    }
}

impl ActiveModelBehavior for ActiveModel {}
