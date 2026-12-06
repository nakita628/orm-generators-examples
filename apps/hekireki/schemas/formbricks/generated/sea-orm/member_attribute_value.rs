use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// One value of one Member attribute for one membership. A member holds several values for a key as
/// several rows ("Sweden", "Norway"). Deleted with the membership or the key.
///
/// @property value - Stored as entered (trimmed). Matching ignores case and surrounding spaces.
/// @property normalizedValue - `lower(trim(value))`, unique per member and key, so "sweden" next to
/// "Sweden" is one value
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "MemberAttributeValue")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
    #[sea_orm(column_name = "attributeKeyId", column_type = "Text")]
    pub attribute_key_id: String,
    #[sea_orm(column_name = "userId", column_type = "Text")]
    pub user_id: String,
    #[sea_orm(column_name = "organizationId", column_type = "Text")]
    pub organization_id: String,
    #[sea_orm(column_type = "Text")]
    pub value: String,
    #[sea_orm(column_name = "normalizedValue", column_type = "Text")]
    pub normalized_value: String,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::member_attribute_key::Entity",
        from = "Column::AttributeKeyId",
        to = "super::member_attribute_key::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "MemberAttributeValue_attributeKeyId_fkey"
    )]
    AttributeKey,
    #[sea_orm(
        belongs_to = "super::membership::Entity",
        from = "(Column::UserId, Column::OrganizationId)",
        to = "(super::membership::Column::UserId, super::membership::Column::OrganizationId)",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "MemberAttributeValue_userId_organizationId_fkey"
    )]
    Membership,
}

impl Related<super::member_attribute_key::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::AttributeKey.def()
    }
}

impl Related<super::membership::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Membership.def()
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
