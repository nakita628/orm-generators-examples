#nullable enable

using NpgsqlTypes;

namespace Langfuse.Models;

public enum EncryptionKeyStatus
{
    [PgName("ACTIVE")]
    Active,

    [PgName("DECRYPT_ONLY")]
    DecryptOnly,
}
