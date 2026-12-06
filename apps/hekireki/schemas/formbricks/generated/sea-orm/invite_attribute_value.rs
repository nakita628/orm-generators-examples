use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// Member attribute values an invite carries. Copied onto the membership when the person accepts.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "InviteAttributeValue")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
    #[sea_orm(column_name = "inviteId", column_type = "Text")]
    pub invite_id: String,
    #[sea_orm(column_name = "attributeKeyId", column_type = "Text")]
    pub attribute_key_id: String,
    #[sea_orm(column_type = "Text")]
    pub value: String,
    #[sea_orm(column_name = "normalizedValue", column_type = "Text")]
    pub normalized_value: String,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::invite::Entity",
        from = "Column::InviteId",
        to = "super::invite::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "InviteAttributeValue_inviteId_fkey"
    )]
    Invite,
    #[sea_orm(
        belongs_to = "super::member_attribute_key::Entity",
        from = "Column::AttributeKeyId",
        to = "super::member_attribute_key::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "InviteAttributeValue_attributeKeyId_fkey"
    )]
    AttributeKey,
}

impl Related<super::invite::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Invite.def()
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
