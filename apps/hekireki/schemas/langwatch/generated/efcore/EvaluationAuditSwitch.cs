#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// The online evaluations a member lets a stronger model judge again; no row means off (ADR-283).
/// </summary>
public partial class EvaluationAuditSwitch
{
    public string MonitorId { get; set; } = null!;

    public string ProjectId { get; set; } = null!;

    public string EnabledById { get; set; } = null!;

    public DateTime EnabledAt { get; set; }
}
