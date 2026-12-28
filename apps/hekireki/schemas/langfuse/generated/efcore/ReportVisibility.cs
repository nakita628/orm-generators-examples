#nullable enable

using NpgsqlTypes;

namespace Langfuse.Models;

public enum ReportVisibility
{
    [PgName("PRIVATE")]
    Private,

    [PgName("PROJECT")]
    Project,
}
