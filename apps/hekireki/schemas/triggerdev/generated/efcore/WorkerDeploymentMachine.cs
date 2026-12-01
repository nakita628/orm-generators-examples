#nullable enable

using System;

namespace Trigger.Models;

/// <summary>
/// The image of a machine from defineMachine() that a deployment built, and its microVM template
/// </summary>
public partial class WorkerDeploymentMachine
{
    public string Id { get; set; } = null!;

    public virtual WorkerDeployment Deployment { get; set; } = null!;

    public string DeploymentId { get; set; } = null!;

    /// <summary>
    /// The id given to defineMachine(), e.g. "coding-box"
    /// </summary>
    public string MachineId { get; set; } = null!;

    /// <summary>
    /// Pinned by digest
    /// </summary>
    public string ImageReference { get; set; } = null!;

    /// <summary>
    /// Key of the microVM template prebuilt from this image, set when the builder succeeds
    /// </summary>
    public string? TemplateKey { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }
}
