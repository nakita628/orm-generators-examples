#nullable enable

using NpgsqlTypes;

namespace Trigger.Models;

public enum RunQueuePlacementReason
{
    [PgName("ENV_PIN")]
    EnvPin,

    [PgName("ORG_PIN")]
    OrgPin,

    [PgName("REBALANCE")]
    Rebalance,

    [PgName("DEFAULT_RULE")]
    DefaultRule,
}
