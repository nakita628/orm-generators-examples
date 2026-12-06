use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// One suspension of one person (account-suspension module, ADR-209): what it changed, so a rerun
/// finishes it and an unsuspend gives back exactly what it took. At most one open row per person
/// (a partial unique index in the migration).
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "AccountSuspension")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "userId", column_type = "Text")]
    pub user_id: String,
    /// suspending, active, failed (out of sweep retries), lifting or lifted.
    #[sea_orm(column_type = "Text")]
    pub status: String,
    #[sea_orm(column_type = "Text")]
    pub reason: String,
    /// Who ran it: { kind: "operator" | "agent", operatorUserId, requesterId?, requestId? }.
    #[sea_orm(column_type = "JsonBinary")]
    pub actor: Json,
    /// The steps the last run could not finish; empty once every step is done.
    #[sea_orm(
        column_name = "failedSteps",
        column_type = "Array(RcOrArc::new(ColumnType::Text))"
    )]
    pub failed_steps: Vec<String>,
    /// Sweep reruns since the last operator run; at 5 the suspension is failed.
    #[sea_orm(default_value = 0)]
    pub retries: i32,
    /// When the last run ended, or a sweep claimed a rerun.
    #[sea_orm(column_name = "lastRunAt", column_type = "custom(\"timestamp(3)\")")]
    pub last_run_at: Option<DateTime>,
    /// What the runs changed, summed.
    #[sea_orm(column_type = "JsonBinary")]
    pub counts: Json,
    /// Organizations shared with another enabled member, left for a person.
    #[sea_orm(
        column_name = "needsHuman",
        column_type = "JsonBinary",
        default_value = "[]"
    )]
    pub needs_human: Json,
    /// Whether the account was already retired before the suspension, so a lift leaves it so.
    #[sea_orm(column_name = "wasDeactivated", default_value = false)]
    pub was_deactivated: bool,
    /// Memberships this suspension disabled, written before each change; a lift re-enables these.
    #[sea_orm(
        column_name = "disabledOrganizationIds",
        column_type = "Array(RcOrArc::new(ColumnType::Text))"
    )]
    pub disabled_organization_ids: Vec<String>,
    /// Projects whose workflow runners this suspension stopped.
    #[sea_orm(
        column_name = "stoppedProjectIds",
        column_type = "Array(RcOrArc::new(ColumnType::Text))"
    )]
    pub stopped_project_ids: Vec<String>,
    #[sea_orm(
        column_name = "suspendedAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub suspended_at: DateTime,
    #[sea_orm(column_name = "updatedAt", column_type = "custom(\"timestamp(3)\")")]
    pub updated_at: DateTime,
    #[sea_orm(column_name = "liftedAt", column_type = "custom(\"timestamp(3)\")")]
    pub lifted_at: Option<DateTime>,
    #[sea_orm(column_name = "liftedByUserId", column_type = "Text")]
    pub lifted_by_user_id: Option<String>,
    #[sea_orm(column_name = "liftReason", column_type = "Text")]
    pub lift_reason: Option<String>,
    /// The lift attempt that may finish the row; a newer attempt overtakes it (ADR-209).
    #[sea_orm(column_name = "liftAttemptId", column_type = "Text")]
    pub lift_attempt_id: Option<String>,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {}

#[async_trait::async_trait]
impl ActiveModelBehavior for ActiveModel {
    async fn before_save<C>(mut self, _db: &C, insert: bool) -> Result<Self, DbErr>
    where
        C: ConnectionTrait,
    {
        let now = chrono::Utc::now().trunc_subsecs(3);
        if insert && self.suspended_at.is_not_set() {
            self.suspended_at = Set(now.naive_utc());
        }
        if !self.updated_at.is_set() {
            self.updated_at = Set(now.naive_utc());
        }
        Ok(self)
    }
}
