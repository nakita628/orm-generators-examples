#nullable enable

using NpgsqlTypes;

namespace Langfuse.Models;

public enum GatewayPolicyType
{
    [PgName("MODEL_ACCESS")]
    ModelAccess,

    [PgName("MODEL_RATE_LIMIT")]
    ModelRateLimit,

    [PgName("MCP_ACCESS")]
    McpAccess,
}
