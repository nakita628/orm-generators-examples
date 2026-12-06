#nullable enable

using NpgsqlTypes;

namespace Formbricks.Models;

public enum ContactDirectoryMatchingKey
{
    [PgName("email")]
    Email,

    [PgName("userId")]
    UserId,
}
