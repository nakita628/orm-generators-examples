#nullable enable

using NpgsqlTypes;

namespace Trigger.Models;

public enum McpConfirmationMode
{
    [PgName("ASK")]
    Ask,

    [PgName("SKIP")]
    Skip,
}
