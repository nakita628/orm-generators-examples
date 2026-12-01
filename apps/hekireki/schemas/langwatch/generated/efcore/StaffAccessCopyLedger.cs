#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// The organization copy ledger (staff-access module ADR-002): which source object a copy made
/// which target object from, so a rerun into the same organization adds only what is new.
/// </summary>
public partial class StaffAccessCopyLedger
{
    public string Id { get; set; } = null!;

    public string RequestId { get; set; } = null!;

    public string SourceOrganizationId { get; set; } = null!;

    public string TargetOrganizationId { get; set; } = null!;

    public string Kind { get; set; } = null!;

    public string SourceId { get; set; } = null!;

    /// <summary>
    /// Null while the source is reserved and its target is not made yet.
    /// </summary>
    public string? TargetId { get; set; }

    public string SourceProjectId { get; set; } = null!;

    public string? TargetProjectId { get; set; }

    /// <summary>
    /// Why the made target is short of its source, e.g. a prompt missing later versions.
    /// </summary>
    public string? Incomplete { get; set; }

    public DateTime CreatedAt { get; set; }
}
