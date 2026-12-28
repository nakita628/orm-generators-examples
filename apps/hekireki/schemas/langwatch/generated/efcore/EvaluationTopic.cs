#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// A topic an online evaluation's topic clustering found (ADR-262): its name, and the centroid and
/// p95 distance later windows assign by. Kept apart from `Topic`, which the daily clustering owns.
/// </summary>
public partial class EvaluationTopic
{
    public string Id { get; set; } = null!;

    public string ProjectId { get; set; } = null!;

    public string MonitorId { get; set; } = null!;

    public string Name { get; set; } = null!;

    public string Centroid { get; set; } = null!;

    public double P95Distance { get; set; }

    public string EmbeddingsModel { get; set; } = null!;

    public DateTime CreatedAt { get; set; }
}
