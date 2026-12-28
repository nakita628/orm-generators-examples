#nullable enable

using NpgsqlTypes;

namespace Langfuse.Models;

public enum HaloAutomationTriggerType
{
    [PgName("SCHEDULE")]
    Schedule,
}
