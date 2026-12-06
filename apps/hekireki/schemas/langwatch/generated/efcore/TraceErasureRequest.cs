#nullable enable

using System;
using System.Collections.Generic;

namespace LangWatch.Models;

/// <summary>
/// The `trace_erasure` aggregate's Postgres projection (ADR-217): one GDPR erasure request, who
/// asked, for whom, which projects and how far each owner got, folded from the request's events.
/// It holds no trace content.
/// </summary>
public partial class TraceErasureRequest
{
    public string Id { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    public string RequestedByUserId { get; set; } = null!;

    public string? Reference { get; set; }

    public string SubjectKind { get; set; } = null!;

    public string? SubjectUserId { get; set; }

    public string Source { get; set; } = null!;

    public List<string>? ProjectIds { get; set; }

    public int TraceCount { get; set; }

    public int ErasedTraceCount { get; set; } = 0;

    public string Status { get; set; } = null!;

    public string Progress { get; set; } = null!;

    public string Timeline { get; set; } = null!;

    public DateTime RequestedAt { get; set; }

    public DateTime? ErasingStartedAt { get; set; }

    public DateTime? FinishedAt { get; set; }

    public string LastAppliedEventId { get; set; } = null!;

    public long LastAcceptedAt { get; set; }

    public long LastOccurredAt { get; set; }

    public string ProjectionVersion { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }
}
