use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "LinkVisitorGroup")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "linkId", column_type = "Text")]
    pub link_id: String,
    #[sea_orm(column_name = "visitorGroupId", column_type = "Text")]
    pub visitor_group_id: String,
    #[sea_orm(
        column_name = "createdAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::link::Entity",
        from = "Column::LinkId",
        to = "super::link::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "LinkVisitorGroup_linkId_fkey"
    )]
    Link,
    #[sea_orm(
        belongs_to = "super::visitor_group::Entity",
        from = "Column::VisitorGroupId",
        to = "super::visitor_group::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "LinkVisitorGroup_visitorGroupId_fkey"
    )]
    VisitorGroup,
}

impl Related<super::link::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Link.def()
    }
}

impl Related<super::visitor_group::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::VisitorGroup.def()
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
