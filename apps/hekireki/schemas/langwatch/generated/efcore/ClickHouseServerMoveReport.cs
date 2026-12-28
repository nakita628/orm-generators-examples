#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// What each serving process follows of a move, stamped by the database's clock. A process that
/// serves (the upgrade ledger's roster) with no report here does not follow moves.
/// </summary>
public partial class ClickHouseServerMoveReport
{
    public string OrganizationId { get; set; } = null!;

    /// <summary>
    /// The process id of the serving roster: `&lt;host&gt;:&lt;pid&gt;:&lt;role&gt;`.
    /// </summary>
    public string ProcessId { get; set; } = null!;

    public int Number { get; set; }

    /// <summary>
    /// Writes that started under an earlier number and still run.
    /// </summary>
    public int EarlierWrites { get; set; }

    public DateTime ReportedAt { get; set; }
}
