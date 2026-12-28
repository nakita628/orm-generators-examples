#nullable enable

namespace LiteLLM.Models;

public partial class LiteLLMArtifactPageTable
{
    public string ArtifactId { get; set; } = null!;

    public string Content { get; set; } = null!;

    public virtual LiteLLMArtifactTable Artifact { get; set; } = null!;
}
