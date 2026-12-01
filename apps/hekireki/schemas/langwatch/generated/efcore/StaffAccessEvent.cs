#nullable enable

using System;
using System.Collections.Generic;

namespace LangWatch.Models;

/// <summary>
/// The trail: one row per call a staff session made, written before its handler ran.
/// </summary>
public partial class StaffAccessEvent
{
    public string Id { get; set; } = null!;

    public string RequestId { get; set; } = null!;

    public DateTime At { get; set; }

    public string Method { get; set; } = null!;

    public string Path { get; set; } = null!;

    public string Operation { get; set; } = null!;

    /// <summary>
    /// The ops function called, its input as JSON, and how many rows it answered.
    /// </summary>
    public string? FunctionName { get; set; }

    public string? FunctionInput { get; set; }

    public int? RowCount { get; set; }

    public List<string>? Permissions { get; set; }

    public string? OrganizationId { get; set; }

    public string? ProjectId { get; set; }

    public int? Status { get; set; }

    public string? ErrorCode { get; set; }

    public int? DurationMs { get; set; }

    public string? IpAddress { get; set; }

    public string? UserAgent { get; set; }
}
