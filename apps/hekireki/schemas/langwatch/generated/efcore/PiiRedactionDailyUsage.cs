#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// PII redaction model usage per UTC day, organization, use ("trace_masking", "evaluator") and
/// outcome, owned by data-privacy: batches, texts, characters, model calls and held repeats.
/// The free columns sum its unpriced calls: billable characters, and what they cost LangWatch.
/// </summary>
public partial class PiiRedactionDailyUsage
{
    public DateOnly Day { get; set; }

    public string OrganizationId { get; set; } = null!;

    public string Use { get; set; } = null!;

    public string Outcome { get; set; } = null!;

    public int Batches { get; set; } = 0;

    public long Texts { get; set; } = 0L;

    public long Characters { get; set; } = 0L;

    public long Calls { get; set; } = 0L;

    public long HeldTexts { get; set; } = 0L;

    public long HeldCalls { get; set; } = 0L;

    public int OversizedBatches { get; set; } = 0;

    public long FreeCharacters { get; set; } = 0L;

    public long FreeCostNanoUsd { get; set; } = 0L;

    public DateTime UpdatedAt { get; set; }
}
