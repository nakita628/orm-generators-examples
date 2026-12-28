#nullable enable

using System;
using System.Collections.Generic;

namespace LiteLLM.Models;

public partial class LiteLLMArtifactTable
{
    public string ArtifactId { get; set; } = null!;

    public string UserId { get; set; } = null!;

    public string? TeamId { get; set; }

    public string Title { get; set; } = null!;

    public string Visibility { get; set; } = "private";

    public string Format { get; set; } = "html";

    public string? StorageUrl { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public virtual LiteLLMUserTable Owner { get; set; } = null!;

    public virtual LiteLLMTeamTable? Team { get; set; }

    public virtual ICollection<LiteLLMArtifactShareTable> Shares { get; set; } = new List<LiteLLMArtifactShareTable>();

    public virtual ICollection<LiteLLMArtifactPageTable> Pages { get; set; } = new List<LiteLLMArtifactPageTable>();

    public virtual ICollection<LiteLLMArtifactCommentTable> Comments { get; set; } = new List<LiteLLMArtifactCommentTable>();
}
