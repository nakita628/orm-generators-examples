#nullable enable

using NpgsqlTypes;

namespace Langfuse.Models;

public enum GatewayModelAccessAssignmentScope
{
    [PgName("ORGANIZATION")]
    Organization,

    [PgName("GROUP")]
    Group,

    [PgName("USER")]
    User,

    [PgName("API_KEY")]
    ApiKey,
}
