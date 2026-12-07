# Better Auth (ENG-1054) two-factor secrets. Supersedes the legacy User.twoFactorSecret /
# User.backupCodes columns (kept until cutover). `secret` and `backupCodes` are encrypted
# at rest by Better Auth using BETTER_AUTH_SECRET.
#
# failedVerificationCount:: Better Auth 1.6.23+ two-factor brute-force lockout: consecutive failed verification attempts.
# lockedUntil:: Better Auth 1.6.23+ two-factor brute-force lockout: set once failedVerificationCount trips the limit.
# lastAcceptedStep:: Formbricks (ENG-7599, ADR 0065): the TOTP time step (Unix time / 30 s) of the last authenticator code
#   accepted, claimed in the verify hook so the same code can't be used twice. Not a Better Auth field.
class TwoFactor < ApplicationRecord
  self.table_name = "TwoFactor"

  attribute :id, default: -> { Cuid.generate }
  attribute :verified, default: true
  attribute :failedVerificationCount, default: 0

  validates :secret, presence: true
  validates :backupCodes, presence: true
  validates :userId, uniqueness: true
  validates :userId, uniqueness: true

  belongs_to :user, foreign_key: "userId", inverse_of: :two_factor
end
