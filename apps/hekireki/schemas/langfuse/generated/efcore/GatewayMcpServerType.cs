#nullable enable

using NpgsqlTypes;

namespace Langfuse.Models;

public enum GatewayMcpServerType
{
    [PgName("REMOTE")]
    Remote,

    [PgName("VIRTUAL")]
    Virtual,
}
