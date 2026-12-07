#nullable enable

using NpgsqlTypes;

namespace Langfuse.Models;

public enum GatewayReasoningLevel
{
    [PgName("MINIMAL")]
    Minimal,

    [PgName("LOW")]
    Low,

    [PgName("MEDIUM")]
    Medium,

    [PgName("HIGH")]
    High,

    [PgName("XHIGH")]
    Xhigh,

    [PgName("MAX")]
    Max,
}
