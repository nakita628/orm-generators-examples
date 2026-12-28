#nullable enable

using NpgsqlTypes;

namespace Langfuse.Models;

public enum GatewayMcpCapability
{
    [PgName("TOOLS")]
    Tools,

    [PgName("PROMPTS")]
    Prompts,

    [PgName("RESOURCES")]
    Resources,
}
