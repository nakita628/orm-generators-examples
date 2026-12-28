#nullable enable

namespace LiteLLM.Models;

public partial class LiteLLMArtifactShareTable
{
    public string ArtifactId { get; set; } = null!;

    public string UserId { get; set; } = null!;

    public virtual LiteLLMArtifactTable Artifact { get; set; } = null!;

    public virtual LiteLLMUserTable User { get; set; } = null!;
}
