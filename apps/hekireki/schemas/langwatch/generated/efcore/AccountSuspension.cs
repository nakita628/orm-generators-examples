#nullable enable

using System;
using System.Collections.Generic;

namespace LangWatch.Models;

/// <summary>
/// One suspension of one person (account-suspension module, ADR-209): what it changed, so a rerun
/// finishes it and an unsuspend gives back exactly what it took. At most one open row per person
/// (a partial unique index in the migration).
/// </summary>
public partial class AccountSuspension
{
    public string Id { get; set; } = null!;

    public string UserId { get; set; } = null!;

    /// <summary>
    /// suspending, active, failed (out of sweep retries), lifting or lifted.
    /// </summary>
    public string Status { get; set; } = null!;

    public string Reason { get; set; } = null!;

    /// <summary>
    /// Who ran it: { kind: "operator" | "agent", operatorUserId, requesterId?, requestId? }.
    /// </summary>
    public string Actor { get; set; } = null!;

    /// <summary>
    /// The steps the last run could not finish; empty once every step is done.
    /// </summary>
    public List<string>? FailedSteps { get; set; } = new List<string>();

    /// <summary>
    /// Sweep reruns since the last operator run; at 5 the suspension is failed.
    /// </summary>
    public int Retries { get; set; } = 0;

    /// <summary>
    /// When the last run ended, or a sweep claimed a rerun.
    /// </summary>
    public DateTime? LastRunAt { get; set; }

    /// <summary>
    /// What the runs changed, summed.
    /// </summary>
    public string Counts { get; set; } = null!;

    /// <summary>
    /// Organizations shared with another enabled member, left for a person.
    /// </summary>
    public string NeedsHuman { get; set; } = "[]";

    /// <summary>
    /// Whether the account was already retired before the suspension, so a lift leaves it so.
    /// </summary>
    public bool WasDeactivated { get; set; } = false;

    /// <summary>
    /// Memberships this suspension disabled, written before each change; a lift re-enables these.
    /// </summary>
    public List<string>? DisabledOrganizationIds { get; set; } = new List<string>();

    /// <summary>
    /// Projects whose workflow runners this suspension stopped.
    /// </summary>
    public List<string>? StoppedProjectIds { get; set; } = new List<string>();

    public DateTime SuspendedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public DateTime? LiftedAt { get; set; }

    public string? LiftedByUserId { get; set; }

    public string? LiftReason { get; set; }

    /// <summary>
    /// The lift attempt that may finish the row; a newer attempt overtakes it (ADR-209).
    /// </summary>
    public string? LiftAttemptId { get; set; }
}
