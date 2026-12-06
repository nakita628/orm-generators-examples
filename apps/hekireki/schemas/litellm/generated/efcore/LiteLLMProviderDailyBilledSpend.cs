#nullable enable

using System;

namespace LiteLLM.Models;

public partial class LiteLLMProviderDailyBilledSpend
{
    public string Provider { get; set; } = null!;

    public string Date { get; set; } = null!;

    public double BilledSpend { get; set; }

    public string Scope { get; set; } = null!;

    public DateTime FetchedAt { get; set; }
}
