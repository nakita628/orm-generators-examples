use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// One condition of a Feedback Dataset's Dashboard Viewer access: the record field `field` equals one of
/// the viewer's values for the Member attribute (ADR-0061). `field` names a string field of the Feedback
/// Record itself or an embedded-data key. A key in use cannot be deleted (`onDelete: Restrict`).
///
/// @property field - A Feedback Record string field id, or `ed:<key>` for an embedded-data key
/// @property attributeKey - The Member attribute matched against; null means the built-in Email
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "FeedbackDirectoryViewerCondition")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
    #[sea_orm(column_name = "feedbackDirectoryId", column_type = "Text")]
    pub feedback_directory_id: String,
    #[sea_orm(column_type = "Text")]
    pub field: String,
    #[sea_orm(column_name = "attributeKeyId", column_type = "Text")]
    pub attribute_key_id: Option<String>,
    #[sea_orm(default_value = 0)]
    pub order: i32,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::feedback_directory::Entity",
        from = "Column::FeedbackDirectoryId",
        to = "super::feedback_directory::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "FeedbackDirectoryViewerCondition_feedbackDirectoryId_fkey"
    )]
    FeedbackDirectory,
    #[sea_orm(
        belongs_to = "super::member_attribute_key::Entity",
        from = "Column::AttributeKeyId",
        to = "super::member_attribute_key::Column::Id",
        on_update = "Cascade",
        on_delete = "Restrict",
        fk_name = "FeedbackDirectoryViewerCondition_attributeKeyId_fkey"
    )]
    AttributeKey,
}

impl Related<super::feedback_directory::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::FeedbackDirectory.def()
    }
}

impl Related<super::member_attribute_key::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::AttributeKey.def()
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
        Ok(self)
    }
}
