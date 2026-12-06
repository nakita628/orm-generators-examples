#nullable enable

using System;
using System.Collections.Generic;

namespace LiteLLM.Models;

public partial class LiteLLMBudgetScope
{
    public string ScopeId { get; set; } = null!;

    public string BudgetId { get; set; } = null!;

    public string AnchorType { get; set; } = null!;

    public string AnchorId { get; set; } = null!;

    public string Match { get; set; } = null!;

    public List<string>? GroupBy { get; set; } = new List<string>();

    public DateTime CreatedAt { get; set; }

    public string CreatedBy { get; set; } = null!;

    public DateTime UpdatedAt { get; set; }

    public string UpdatedBy { get; set; } = null!;

    public virtual LiteLLMBudgetTable Budget { get; set; } = null!;
}
