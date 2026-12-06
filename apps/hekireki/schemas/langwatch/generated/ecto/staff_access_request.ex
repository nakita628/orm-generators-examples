defmodule LangWatch.StaffAccessRequest do
  @moduledoc """
  One staff access request and, once redeemed, the one-hour session it became.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          requester_id: String.t(),
          owner_user_id: String.t(),
          scopes: [String.t()],
          functions: [String.t()],
          organization_id: String.t() | nil,
          organization_name: String.t() | nil,
          counterpart_organization_id: String.t() | nil,
          counterpart_organization_name: String.t() | nil,
          copy_grant: [String.t()],
          subject_user_ids: [String.t()],
          banned_domains: [String.t()],
          plus_address_domains: [String.t()],
          plus_address_change: String.t() | nil,
          lease_minutes: integer() | nil,
          feature_flag_key: String.t() | nil,
          feature_flag_enabled: boolean() | nil,
          feature_flag_organization_ids: [String.t()],
          reason: String.t(),
          code_challenge: String.t(),
          machine: String.t(),
          request_ip: String.t() | nil,
          status: String.t(),
          expires_at: DateTime.t(),
          approved_at: DateTime.t() | nil,
          spend_approved: boolean(),
          approval_credential_id: String.t() | nil,
          approval_signature: String.t() | nil,
          signed_hash: String.t() | nil,
          redeemed_at: DateTime.t() | nil,
          pinned_ip: String.t() | nil,
          api_key_id: String.t() | nil,
          hashed_ops_token: String.t() | nil,
          ops_token_lookup_id: String.t() | nil,
          access_expires_at: DateTime.t() | nil,
          revoked_at: DateTime.t() | nil,
          revoked_by_user_id: String.t() | nil,
          revoke_cause: String.t() | nil,
          end_audited_at: DateTime.t() | nil,
          inserted_at: DateTime.t()
        }

  schema "StaffAccessRequest" do
    field(:id, :string, primary_key: true)
    field(:requester_id, :string, source: :requesterId)
    field(:owner_user_id, :string, source: :ownerUserId)
    field(:scopes, {:array, :string})
    # The ops functions the approval named; the passkey signed this list.
    field(:functions, {:array, :string})
    field(:organization_id, :string, source: :organizationId)
    field(:organization_name, :string, source: :organizationName)
    # A copy side's other organization, signed with the approval (staff-access module ADR-002).
    field(:counterpart_organization_id, :string, source: :counterpartOrganizationId)
    field(:counterpart_organization_name, :string, source: :counterpartOrganizationName)
    # What a copy target may create, fixed when asked; shown, signed and enforced as stored.
    field(:copy_grant, {:array, :string}, source: :copyGrant)
    # The people an `account:suspend` request names; the passkey signs them (ADR-209).
    field(:subject_user_ids, {:array, :string}, source: :subjectUserIds)
    # The domains a `signup:ban-domain` request names; the passkey signs them (ADR-218).
    field(:banned_domains, {:array, :string}, source: :bannedDomains)
    # The domains a `signup:allow-plus-domain` request names; the passkey signs them (ADR-221).
    field(:plus_address_domains, {:array, :string}, source: :plusAddressDomains)
    # `allow` or `remove`, only on a `signup:allow-plus-domain` request; signed (ADR-221).
    field(:plus_address_change, :string, source: :plusAddressChange)
    # How long an `ops:lease` lasts from its redeem; the passkey signs it (ADR-219).
    field(:lease_minutes, :integer, source: :leaseMinutes)
    # The flag a `platform:feature-flag-rule` request sets, the value, and the organizations it
    # names; the passkey signs all three (ADR-222).
    field(:feature_flag_key, :string, source: :featureFlagKey)
    field(:feature_flag_enabled, :boolean, source: :featureFlagEnabled)
    field(:feature_flag_organization_ids, {:array, :string}, source: :featureFlagOrganizationIds)
    field(:reason, :string)
    field(:code_challenge, :string, source: :codeChallenge)
    field(:machine, :string)
    field(:request_ip, :string, source: :requestIp)
    field(:status, :string)
    field(:expires_at, LangWatch.PrismaDateTime, source: :expiresAt)
    field(:approved_at, LangWatch.PrismaDateTime, source: :approvedAt)
    field(:spend_approved, :boolean, default: false, source: :spendApproved)
    field(:approval_credential_id, :string, source: :approvalCredentialId)
    field(:approval_signature, :string, source: :approvalSignature)
    field(:signed_hash, :string, source: :signedHash)
    field(:redeemed_at, LangWatch.PrismaDateTime, source: :redeemedAt)
    field(:pinned_ip, :string, source: :pinnedIp)
    field(:api_key_id, :string, source: :apiKeyId)
    field(:hashed_ops_token, :string, source: :hashedOpsToken)
    field(:ops_token_lookup_id, :string, source: :opsTokenLookupId)
    field(:access_expires_at, LangWatch.PrismaDateTime, source: :accessExpiresAt)
    field(:revoked_at, LangWatch.PrismaDateTime, source: :revokedAt)
    field(:revoked_by_user_id, :string, source: :revokedByUserId)
    field(:revoke_cause, :string, source: :revokeCause)
    field(:end_audited_at, LangWatch.PrismaDateTime, source: :endAuditedAt)
    timestamps(inserted_at_source: :createdAt, updated_at: false)
  end
end