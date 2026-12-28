#nullable enable

using System;
using System.Collections.Generic;

namespace LiteLLM.Models;

public partial class LiteLLMOrganizationBudgetEmail
{
    public string OrganizationId { get; set; } = null!;

    public string Period { get; set; } = null!;

    public string Percentage { get; set; } = null!;

    public DateTime? BudgetResetAt { get; set; }

    public double Spend { get; set; }

    public double MaxBudget { get; set; }

    public List<string>? Pending { get; set; }

    public DateTime? NextAttemptAt { get; set; } = DateTime.UtcNow;

    public int Attempt { get; set; } = 0;

    public virtual LiteLLMOrganizationTable Organization { get; set; } = null!;
}
