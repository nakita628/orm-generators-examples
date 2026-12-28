#nullable enable

using System;
using System.Collections.Generic;

namespace LiteLLM.Models;

public partial class LiteLLMArtifactCommentTable
{
    public string ArtifactId { get; set; } = null!;

    public string CommentId { get; set; } = null!;

    public string? UserId { get; set; }

    public string? ParentId { get; set; }

    public string? Body { get; set; }

    public string? ContentHash { get; set; }

    public int? QuoteStart { get; set; }

    public int? QuoteEnd { get; set; }

    public string? Quote { get; set; }

    public bool Resolved { get; set; } = false;

    public DateTime CreatedAt { get; set; }

    public virtual LiteLLMArtifactTable Artifact { get; set; } = null!;

    public virtual LiteLLMUserTable? Author { get; set; }

    public virtual LiteLLMArtifactCommentTable? Parent { get; set; }

    public virtual ICollection<LiteLLMArtifactCommentTable> Replies { get; set; } = new List<LiteLLMArtifactCommentTable>();
}
