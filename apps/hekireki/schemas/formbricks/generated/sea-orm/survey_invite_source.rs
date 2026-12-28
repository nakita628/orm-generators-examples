use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

/// Where a survey invite was made: through the Invites API (or its MCP tools) or by a workflow's Create
/// invite step.
#[derive(Debug, Clone, PartialEq, Eq, EnumIter, DeriveActiveEnum, Serialize, Deserialize)]
#[sea_orm(rs_type = "String", db_type = "Enum", enum_name = "SurveyInviteSource")]
pub enum SurveyInviteSource {
    #[sea_orm(string_value = "api")]
    Api,
    #[sea_orm(string_value = "workflow")]
    Workflow,
}
