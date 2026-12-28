#nullable enable

using NpgsqlTypes;

namespace Langfuse.Models;

public enum BlobStorageIntegrationScope
{
    [PgName("PROJECT")]
    Project,

    [PgName("ORGANIZATION")]
    Organization,
}
