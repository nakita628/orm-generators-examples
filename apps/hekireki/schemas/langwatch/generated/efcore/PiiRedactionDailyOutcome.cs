#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// Strict batches routed to the PII redaction model, per UTC day, organization and outcome, owned
/// by data-privacy: "ok" or "held" when the model answered, else the reason it fell back to Presidio.
/// </summary>
public partial class PiiRedactionDailyOutcome
{
    public DateOnly Day { get; set; }

    public string OrganizationId { get; set; } = null!;

    public string Outcome { get; set; } = null!;

    public int Batches { get; set; } = 0;

    public DateTime UpdatedAt { get; set; }
}
