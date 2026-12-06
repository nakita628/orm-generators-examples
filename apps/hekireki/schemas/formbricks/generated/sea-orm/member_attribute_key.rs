use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// A Member attribute key (ENG-7468): one entry of an organization-wide list that Owners and Managers
/// define, such as Country. Dashboard Viewer access matches a Feedback Record field against a viewer's
/// values for a key. The built-in Email attribute is never stored: it is read from the login email.
///
/// @property key - The identifier used in Dashboard Viewer access and CSV columns. Never changes.
/// @property label - The name shown as a column and field label
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "MemberAttributeKey")]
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
    #[sea_orm(column_name = "organizationId", column_type = "Text")]
    pub organization_id: String,
    #[sea_orm(column_type = "Text")]
    pub key: String,
    #[sea_orm(column_type = "Text")]
    pub label: String,
    #[sea_orm(column_type = "Text")]
    pub description: Option<String>,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::organization::Entity",
        from = "Column::OrganizationId",
        to = "super::organization::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "MemberAttributeKey_organizationId_fkey"
    )]
    Organization,
    #[sea_orm(has_many = "super::member_attribute_value::Entity")]
    Values,
    #[sea_orm(has_many = "super::invite_attribute_value::Entity")]
    InviteValues,
    #[sea_orm(has_many = "super::feedback_directory_viewer_condition::Entity")]
    DashboardViewerAccess,
}

impl Related<super::organization::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Organization.def()
    }
}

impl Related<super::member_attribute_value::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Values.def()
    }
}

impl Related<super::invite_attribute_value::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::InviteValues.def()
    }
}

impl Related<super::feedback_directory_viewer_condition::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::DashboardViewerAccess.def()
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
