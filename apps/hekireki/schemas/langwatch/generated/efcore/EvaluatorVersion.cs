#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// One immutable snapshot of an evaluator; the Evaluator row is always the latest.
/// </summary>
public partial class EvaluatorVersion
{
    public string Id { get; set; } = null!;

    public string ProjectId { get; set; } = null!;

    public string EvaluatorId { get; set; } = null!;

    public int Version { get; set; }

    public string Name { get; set; } = null!;

    public string Type { get; set; } = null!;

    public string Config { get; set; } = null!;

    /// <summary>
    /// The engine this version snapshots (ADR-234); null for versions written before it.
    /// </summary>
    public string? Engine { get; set; }

    public string? WorkflowId { get; set; }

    /// <summary>
    /// The workflow version this version runs; null runs the published one.
    /// </summary>
    public string? WorkflowVersionId { get; set; }

    public string? CommitMessage { get; set; }

    public string? AuthorId { get; set; }

    /// <summary>
    /// "user", "api_key" or "system": who wrote the version when authorId is null.
    /// </summary>
    public string? AuthorKind { get; set; }

    public DateTime CreatedAt { get; set; }
}
