#nullable enable

using NpgsqlTypes;

namespace OpenPanel.Models;

public enum ProfileDeletionStatus
{
    [PgName("pending")]
    Pending,

    [PgName("hidden")]
    Hidden,

    [PgName("done")]
    Done,
}
