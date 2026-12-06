use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// One staff access request and, once redeemed, the one-hour session it became.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "StaffAccessRequest")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "requesterId", column_type = "Text")]
    pub requester_id: String,
    #[sea_orm(column_name = "ownerUserId", column_type = "Text")]
    pub owner_user_id: String,
    #[sea_orm(column_type = "Array(RcOrArc::new(ColumnType::Text))")]
    pub scopes: Vec<String>,
    /// The ops functions the approval named; the passkey signed this list.
    #[sea_orm(column_type = "Array(RcOrArc::new(ColumnType::Text))")]
    pub functions: Vec<String>,
    #[sea_orm(column_name = "organizationId", column_type = "Text")]
    pub organization_id: Option<String>,
    #[sea_orm(column_name = "organizationName", column_type = "Text")]
    pub organization_name: Option<String>,
    /// A copy side's other organization, signed with the approval (staff-access module ADR-002).
    #[sea_orm(column_name = "counterpartOrganizationId", column_type = "Text")]
    pub counterpart_organization_id: Option<String>,
    #[sea_orm(column_name = "counterpartOrganizationName", column_type = "Text")]
    pub counterpart_organization_name: Option<String>,
    /// What a copy target may create, fixed when asked; shown, signed and enforced as stored.
    #[sea_orm(
        column_name = "copyGrant",
        column_type = "Array(RcOrArc::new(ColumnType::Text))"
    )]
    pub copy_grant: Vec<String>,
    /// The people an `account:suspend` request names; the passkey signs them (ADR-209).
    #[sea_orm(
        column_name = "subjectUserIds",
        column_type = "Array(RcOrArc::new(ColumnType::Text))"
    )]
    pub subject_user_ids: Vec<String>,
    /// The domains a `signup:ban-domain` request names; the passkey signs them (ADR-218).
    #[sea_orm(
        column_name = "bannedDomains",
        column_type = "Array(RcOrArc::new(ColumnType::Text))"
    )]
    pub banned_domains: Vec<String>,
    /// The domains a `signup:allow-plus-domain` request names; the passkey signs them (ADR-221).
    #[sea_orm(
        column_name = "plusAddressDomains",
        column_type = "Array(RcOrArc::new(ColumnType::Text))"
    )]
    pub plus_address_domains: Vec<String>,
    /// `allow` or `remove`, only on a `signup:allow-plus-domain` request; signed (ADR-221).
    #[sea_orm(column_name = "plusAddressChange", column_type = "Text")]
    pub plus_address_change: Option<String>,
    /// How long an `ops:lease` lasts from its redeem; the passkey signs it (ADR-219).
    #[sea_orm(column_name = "leaseMinutes")]
    pub lease_minutes: Option<i32>,
    /// The flag a `platform:feature-flag-rule` request sets, the value, and the organizations it
    /// names; the passkey signs all three (ADR-222).
    #[sea_orm(column_name = "featureFlagKey", column_type = "Text")]
    pub feature_flag_key: Option<String>,
    #[sea_orm(column_name = "featureFlagEnabled")]
    pub feature_flag_enabled: Option<bool>,
    #[sea_orm(
        column_name = "featureFlagOrganizationIds",
        column_type = "Array(RcOrArc::new(ColumnType::Text))"
    )]
    pub feature_flag_organization_ids: Vec<String>,
    #[sea_orm(column_type = "Text")]
    pub reason: String,
    #[sea_orm(column_name = "codeChallenge", column_type = "Text")]
    pub code_challenge: String,
    #[sea_orm(column_type = "Text")]
    pub machine: String,
    #[sea_orm(column_name = "requestIp", column_type = "Text")]
    pub request_ip: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub status: String,
    #[sea_orm(column_name = "expiresAt", column_type = "custom(\"timestamp(3)\")")]
    pub expires_at: DateTime,
    #[sea_orm(column_name = "approvedAt", column_type = "custom(\"timestamp(3)\")")]
    pub approved_at: Option<DateTime>,
    #[sea_orm(column_name = "spendApproved", default_value = false)]
    pub spend_approved: bool,
    #[sea_orm(column_name = "approvalCredentialId", column_type = "Text")]
    pub approval_credential_id: Option<String>,
    #[sea_orm(column_name = "approvalSignature", column_type = "Text")]
    pub approval_signature: Option<String>,
    #[sea_orm(column_name = "signedHash", column_type = "Text")]
    pub signed_hash: Option<String>,
    #[sea_orm(column_name = "redeemedAt", column_type = "custom(\"timestamp(3)\")")]
    pub redeemed_at: Option<DateTime>,
    #[sea_orm(column_name = "pinnedIp", column_type = "Text")]
    pub pinned_ip: Option<String>,
    #[sea_orm(unique)]
    #[sea_orm(column_name = "apiKeyId", column_type = "Text")]
    pub api_key_id: Option<String>,
    #[sea_orm(column_name = "hashedOpsToken", column_type = "Text")]
    pub hashed_ops_token: Option<String>,
    #[sea_orm(unique)]
    #[sea_orm(column_name = "opsTokenLookupId", column_type = "Text")]
    pub ops_token_lookup_id: Option<String>,
    #[sea_orm(
        column_name = "accessExpiresAt",
        column_type = "custom(\"timestamp(3)\")"
    )]
    pub access_expires_at: Option<DateTime>,
    #[sea_orm(column_name = "revokedAt", column_type = "custom(\"timestamp(3)\")")]
    pub revoked_at: Option<DateTime>,
    #[sea_orm(column_name = "revokedByUserId", column_type = "Text")]
    pub revoked_by_user_id: Option<String>,
    #[sea_orm(column_name = "revokeCause", column_type = "Text")]
    pub revoke_cause: Option<String>,
    #[sea_orm(column_name = "endAuditedAt", column_type = "custom(\"timestamp(3)\")")]
    pub end_audited_at: Option<DateTime>,
    #[sea_orm(
        column_name = "createdAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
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
        if insert && self.created_at.is_not_set() {
            self.created_at = Set(now.naive_utc());
        }
        Ok(self)
    }
}
