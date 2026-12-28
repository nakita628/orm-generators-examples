#nullable enable

using NpgsqlTypes;

namespace Plunk.Models;

public enum MfaFactorType
{
    [PgName("TOTP")]
    Totp,

    [PgName("PASSKEY")]
    Passkey,
}
