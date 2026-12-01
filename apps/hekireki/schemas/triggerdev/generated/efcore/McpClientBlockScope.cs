#nullable enable

using NpgsqlTypes;

namespace Trigger.Models;

public enum McpClientBlockScope
{
    [PgName("CONNECTION")]
    Connection,

    [PgName("ORGANIZATION_CLIENT")]
    OrganizationClient,
}
