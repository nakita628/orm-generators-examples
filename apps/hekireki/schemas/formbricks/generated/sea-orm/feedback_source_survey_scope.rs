use super::feedback_source_element_scope::FeedbackSourceElementScope;
use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

/// Question selection for one survey, retained when it has no eligible elements.
/// Reconciliation reads this scope. FeedbackSource.elementScope is a summary for legacy readers.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "FeedbackSourceSurveyScope")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_name = "workspaceId", column_type = "Text")]
    pub workspace_id: String,
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub feedback_source_id: String,
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_name = "surveyId", column_type = "Text")]
    pub survey_id: String,
    #[sea_orm(column_name = "elementScope", default_value = "specific")]
    pub element_scope: FeedbackSourceElementScope,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::feedback_source::Entity",
        from = "(Column::FeedbackSourceId, Column::WorkspaceId)",
        to = "(super::feedback_source::Column::Id, super::feedback_source::Column::WorkspaceId)",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "FeedbackSourceSurveyScope_feedback_source_id_workspaceId_fkey"
    )]
    FeedbackSource,
    #[sea_orm(
        belongs_to = "super::survey::Entity",
        from = "(Column::SurveyId, Column::WorkspaceId)",
        to = "(super::survey::Column::Id, super::survey::Column::WorkspaceId)",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "FeedbackSourceSurveyScope_surveyId_workspaceId_fkey"
    )]
    Survey,
}

impl Related<super::feedback_source::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::FeedbackSource.def()
    }
}

impl Related<super::survey::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Survey.def()
    }
}

impl ActiveModelBehavior for ActiveModel {}
