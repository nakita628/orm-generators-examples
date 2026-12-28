use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// Represents a person or user who can receive and respond to surveys.
/// Contacts belong to a contact directory and can have multiple attributes and responses.
///
/// @property id - Unique identifier for the contact
/// @property directory - The contact directory this contact belongs to
/// @property workspace - The workspace the contact was created from; never used for lookup or access
/// @property responses - Survey responses from this contact
/// @property attributes - Custom attributes associated with this contact
/// @property displays - Record of surveys shown to this contact
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "Contact")]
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
        fk_name = "Contact_workspaceId_fkey"
    )]
    Workspace,
    #[sea_orm(
        belongs_to = "super::contact_directory::Entity",
        from = "Column::DirectoryId",
        to = "super::contact_directory::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "Contact_directoryId_fkey"
    )]
    Directory,
    #[sea_orm(has_many = "super::response::Entity")]
    Responses,
    #[sea_orm(has_many = "super::contact_attribute::Entity")]
    Attributes,
    #[sea_orm(has_many = "super::display::Entity")]
    Displays,
    #[sea_orm(has_many = "super::survey_invite::Entity")]
    SurveyInvites,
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

impl Related<super::response::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Responses.def()
    }
}

impl Related<super::contact_attribute::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Attributes.def()
    }
}

impl Related<super::display::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Displays.def()
    }
}

impl Related<super::survey_invite::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::SurveyInvites.def()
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
