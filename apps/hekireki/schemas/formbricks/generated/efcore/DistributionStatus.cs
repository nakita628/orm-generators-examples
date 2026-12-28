#nullable enable

using NpgsqlTypes;

namespace Formbricks.Models;

/// <summary>
/// draft → active (publish); active ⇄ paused; active or paused → archived; archived → paused (unarchive).
/// A draft is deleted, not archived.
/// </summary>
public enum DistributionStatus
{
    [PgName("draft")]
    Draft,

    [PgName("active")]
    Active,

    [PgName("paused")]
    Paused,

    [PgName("archived")]
    Archived,
}
