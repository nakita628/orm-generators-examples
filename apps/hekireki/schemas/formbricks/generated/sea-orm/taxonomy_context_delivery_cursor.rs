use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

/// One instance-level cursor bounds repair scans; it carries no context or answer content.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "TaxonomyContextDeliveryCursor")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    pub id: i32,
    #[sea_orm(column_name = "lastDatasetId", column_type = "Text")]
    pub last_dataset_id: Option<String>,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {}

impl ActiveModelBehavior for ActiveModel {}
