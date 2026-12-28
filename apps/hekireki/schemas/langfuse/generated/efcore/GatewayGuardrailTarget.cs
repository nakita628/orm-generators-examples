#nullable enable

using NpgsqlTypes;

namespace Langfuse.Models;

public enum GatewayGuardrailTarget
{
    [PgName("LAST_TURN")]
    LastTurn,

    [PgName("ENTIRE_INPUT")]
    EntireInput,

    [PgName("OUTPUT")]
    Output,

    [PgName("TOOL_CALL_ARGUMENTS")]
    ToolCallArguments,

    [PgName("TOOL_CALL_RESULTS")]
    ToolCallResults,
}
