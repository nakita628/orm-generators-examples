defmodule Formbricks.TwoFactor do
  @moduledoc """
  Better Auth (ENG-1054) two-factor secrets. Supersedes the legacy User.twoFactorSecret /
  User.backupCodes columns (kept until cutover). `secret` and `backupCodes` are encrypted
  at rest by Better Auth using BETTER_AUTH_SECRET.
  """

  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          id: String.t(),
          secret: String.t(),
          backup_codes: String.t(),
          verified: boolean(),
          failed_verification_count: integer(),
          locked_until: DateTime.t() | nil,
          last_accepted_step: integer() | nil,
          user: Formbricks.User.t() | nil
        }

  schema "TwoFactor" do
    field(:id, :string, primary_key: true)
    field(:secret, :string)
    field(:backup_codes, :string, source: :backupCodes)
    field(:verified, :boolean, default: true)
    # Better Auth 1.6.23+ two-factor brute-force lockout: consecutive failed verification attempts.
    field(:failed_verification_count, :integer, default: 0, source: :failedVerificationCount)
    # Better Auth 1.6.23+ two-factor brute-force lockout: set once failedVerificationCount trips the limit.
    field(:locked_until, Formbricks.PrismaDateTime, source: :lockedUntil)
    # Formbricks (ENG-7599, ADR 0065): the TOTP time step (Unix time / 30 s) of the last authenticator code
    # accepted, claimed in the verify hook so the same code can't be used twice. Not a Better Auth field.
    field(:last_accepted_step, :integer, source: :lastAcceptedStep)
    field(:user_id, :string, source: :userId)
    belongs_to(:user, Formbricks.User, foreign_key: :user_id, define_field: false, type: :string)
  end
end