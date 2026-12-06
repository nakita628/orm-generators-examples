use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "CreditBalance")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(unique)]
    #[sea_orm(column_name = "teamId")]
    pub team_id: Option<i32>,
    #[sea_orm(unique)]
    #[sea_orm(column_name = "userId")]
    pub user_id: Option<i32>,
    #[sea_orm(column_name = "additionalCredits", default_value = 0)]
    pub additional_credits: i32,
    #[sea_orm(
        column_name = "limitReachedAt",
        column_type = "custom(\"timestamp(3)\")"
    )]
    pub limit_reached_at: Option<DateTime>,
    #[sea_orm(
        column_name = "warningSentAt",
        column_type = "custom(\"timestamp(3)\")"
    )]
    pub warning_sent_at: Option<DateTime>,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::team::Entity",
        from = "Column::TeamId",
        to = "super::team::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "CreditBalance_teamId_fkey"
    )]
    Team,
    #[sea_orm(
        belongs_to = "super::user::Entity",
        from = "Column::UserId",
        to = "super::user::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "CreditBalance_userId_fkey"
    )]
    User,
    #[sea_orm(has_many = "super::credit_expense_log::Entity")]
    ExpenseLogs,
    #[sea_orm(has_many = "super::credit_purchase_log::Entity")]
    PurchaseLogs,
}

impl Related<super::team::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Team.def()
    }
}

impl Related<super::user::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::User.def()
    }
}

impl Related<super::credit_expense_log::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::ExpenseLogs.def()
    }
}

impl Related<super::credit_purchase_log::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::PurchaseLogs.def()
    }
}

impl ActiveModelBehavior for ActiveModel {
    fn new() -> Self {
        Self {
            id: Set(uuid::Uuid::new_v4().to_string()),
            ..ActiveModelTrait::default()
        }
    }
}
