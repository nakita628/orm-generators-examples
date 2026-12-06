use super::contact_attribute_data_type::ContactAttributeDataType;
use super::contact_attribute_type::ContactAttributeType;
use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// Defines the possible attributes that can be assigned to contacts.
/// Acts as a schema for contact attributes within a workspace.
///
/// @property id - Unique identifier for the attribute key
/// @property isUnique - Whether the attribute must have unique values across contacts
/// @property key - The attribute identifier used in the system
/// @property name - Display name for the attribute
/// @property type - Whether this is a default or custom attribute
/// @property dataType - The data type of the attribute (string, number, date)
/// @property directory - The contact directory this attribute key belongs to
/// @property workspace - The workspace the key was created from; never used for lookup or access
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "ContactAttributeKey")]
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
    #[sea_orm(column_name = "isUnique", default_value = false)]
    pub is_unique: bool,
    #[sea_orm(column_type = "Text")]
    pub key: String,
    #[sea_orm(column_type = "Text")]
    pub name: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub description: Option<String>,
    #[sea_orm(default_value = "custom")]
    pub r#type: ContactAttributeType,
    #[sea_orm(column_name = "dataType", default_value = "string")]
    pub data_type: ContactAttributeDataType,
    #[sea_orm(column_name = "workspaceId", column_type = "Text")]
    pub workspace_id: Option<String>,
    #[sea_orm(column_name = "directoryId", column_type = "Text")]
    pub directory_id: Option<String>,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::workspace::Entity",
        from = "Column::WorkspaceId",
        to = "super::workspace::Column::Id",
        on_update = "Cascade",
        on_delete = "SetNull",
        fk_name = "ContactAttributeKey_workspaceId_fkey"
    )]
    Workspace,
    #[sea_orm(
        belongs_to = "super::contact_directory::Entity",
        from = "Column::DirectoryId",
        to = "super::contact_directory::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "ContactAttributeKey_directoryId_fkey"
    )]
    Directory,
    #[sea_orm(has_many = "super::contact_attribute::Entity")]
    Attributes,
    #[sea_orm(has_many = "super::survey_attribute_filter::Entity")]
    AttributeFilters,
}

impl Related<super::workspace::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Workspace.def()
    }
}

impl Related<super::contact_directory::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Directory.def()
    }
}

impl Related<super::contact_attribute::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Attributes.def()
    }
}

impl Related<super::survey_attribute_filter::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::AttributeFilters.def()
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
