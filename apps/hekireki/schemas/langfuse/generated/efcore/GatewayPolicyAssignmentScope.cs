#nullable enable

using NpgsqlTypes;

namespace Langfuse.Models;

public enum GatewayPolicyAssignmentScope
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
