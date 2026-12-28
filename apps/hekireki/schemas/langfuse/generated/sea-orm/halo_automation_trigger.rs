use super::halo_automation_trigger_type::HaloAutomationTriggerType;
use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "halo_automation_triggers")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_type = "Text")]
    pub automation_id: String,
    pub r#type: HaloAutomationTriggerType,
    pub position: i32,
    #[sea_orm(column_type = "Text")]
    pub cron: String,
    #[sea_orm(column_type = "Text")]
    pub time_zone: String,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::halo_automation::Entity",
        from = "Column::AutomationId",
        to = "super::halo_automation::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "halo_automation_triggers_automation_id_fkey"
    )]
    Automation,
}

impl Related<super::halo_automation::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Automation.def()
    }
}

impl ActiveModelBehavior for ActiveModel {}
