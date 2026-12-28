use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

/// A collaborator's level on a survey: `read` views it and its responses, `write` also edits, archives and
/// deletes it. Neither changes its visibility or its collaborators.
#[derive(Debug, Clone, PartialEq, Eq, EnumIter, DeriveActiveEnum, Serialize, Deserialize)]
#[sea_orm(
    rs_type = "String",
    db_type = "Enum",
    enum_name = "SurveyCollaboratorPermission"
)]
pub enum SurveyCollaboratorPermission {
    #[sea_orm(string_value = "read")]
    Read,
    #[sea_orm(string_value = "write")]
    Write,
}
