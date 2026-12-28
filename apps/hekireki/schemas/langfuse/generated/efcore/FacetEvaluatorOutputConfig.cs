#nullable enable

using System;

namespace Langfuse.Models;

public partial class FacetEvaluatorOutputConfig
{
    public string EvaluatorId { get; set; } = null!;

    public virtual Evaluator Evaluator { get; set; } = null!;

    public string ProjectId { get; set; } = null!;

    public virtual Project Project { get; set; } = null!;

    public string Clustering { get; set; } = "{}";

    public string Display { get; set; } = "{}";

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }
}
