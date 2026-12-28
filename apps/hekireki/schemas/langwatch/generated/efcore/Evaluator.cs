#nullable enable

using System;
using System.Collections.Generic;

namespace LangWatch.Models;

public partial class Evaluator
{
    public string Id { get; set; } = null!;

    public string ProjectId { get; set; } = null!;

    public virtual Project Project { get; set; } = null!;

    public string Name { get; set; } = null!;

    public string? Slug { get; set; }

    public string Type { get; set; } = null!;

    public string Config { get; set; } = null!;

    /// <summary>
    /// How the evaluator judges (evaluatorEngineSchema, ADR-234); null until a write records it.
    /// </summary>
    public string? Engine { get; set; }

    public string? WorkflowId { get; set; }

    public virtual Workflow? Workflow { get; set; }

    /// <summary>
    /// The workflow version a workflow evaluator runs; null runs the published one.
    /// </summary>
    public string? WorkflowVersionId { get; set; }

    public string? CopiedFromEvaluatorId { get; set; }

    public virtual Evaluator? CopiedFrom { get; set; }

    public virtual ICollection<Evaluator> CopiedEvaluators { get; set; } = new List<Evaluator>();

    /// <summary>
    /// The shipped template this evaluator was made from and its version (ADR-265); never re-synced.
    /// </summary>
    public string? TemplateId { get; set; }

    public int? TemplateVersion { get; set; }

    public virtual ICollection<Monitor> Monitors { get; set; } = new List<Monitor>();

    public virtual ICollection<GatewayGuardrail> GatewayGuardrails { get; set; } = new List<GatewayGuardrail>();

    public DateTime? ArchivedAt { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public string? CreatedById { get; set; }

    public string? UpdatedById { get; set; }
}
