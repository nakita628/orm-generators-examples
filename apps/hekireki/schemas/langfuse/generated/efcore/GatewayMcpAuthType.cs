#nullable enable

using NpgsqlTypes;

namespace Langfuse.Models;

public enum GatewayMcpAuthType
{
    [PgName("NONE")]
    None,

    [PgName("API_KEY_SHARED")]
    ApiKeyShared,

    [PgName("API_KEY_USER")]
    ApiKeyUser,

    [PgName("OAUTH_USER")]
    OauthUser,

    [PgName("OAUTH_CLIENT_CREDENTIALS")]
    OauthClientCredentials,
}
