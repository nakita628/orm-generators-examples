#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// An organization whose PII redaction model LangWatch pays for, owned by data-privacy: when one
/// of its admins accepted paying instead, whether staff keep it free whatever its admins change,
/// and the last month operators heard its cap was reached.
/// </summary>
public partial class PiiModelFinancing
{
    public string OrganizationId { get; set; } = null!;

    public DateTime? EndedAt { get; set; }

    public string? EndedByUserId { get; set; }

    public bool KeptFree { get; set; } = false;

    public DateOnly? CapNoticedMonth { get; set; }

    /// <summary>
    /// Staff keep PII checks free up to this much a month at list price; null when not.
    /// </summary>
    public long? ChecksFreeMonthlyNanoUsd { get; set; }

    /// <summary>
    /// The monthly maximum staff set on PII checks; null for the default.
    /// </summary>
    public long? ChecksMaximumNanoUsd { get; set; }

    /// <summary>
    /// The last maximum notice sent for checks, kept as capNoticedMonth is.
    /// </summary>
    public DateOnly? ChecksNoticedMonth { get; set; }

    /// <summary>
    /// The maximum that notice named, and whether the checks were paid for; another has its own.
    /// </summary>
    public long? ChecksNoticedMaximumNanoUsd { get; set; }

    public bool? ChecksNoticedCharged { get; set; }

    public DateTime UpdatedAt { get; set; }
}
