#nullable enable

using NpgsqlTypes;

namespace Langfuse.Models;

public enum GatewayGuardrailScope
{
    [PgName("LAST_TURN")]
    LastTurn,

    [PgName("ENTIRE_INPUT")]
    EntireInput,

    [PgName("OUTPUT")]
    Output,

    [PgName("LAST_TURN_AND_OUTPUT")]
    LastTurnAndOutput,

    [PgName("ENTIRE_INPUT_AND_OUTPUT")]
    EntireInputAndOutput,
}
