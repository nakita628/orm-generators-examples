#nullable enable

using System;
using System.Collections.Generic;

namespace OpenPanel.Models;

public partial class ProfileDeletion
{
    public Guid Id { get; set; }

    public virtual Project Project { get; set; } = null!;

    public string ProjectId { get; set; } = null!;

    public string? ProfileId { get; set; }

    public ProfileDeletionStatus Status { get; set; } = ProfileDeletionStatus.Pending;

    public DateTime RequestedAt { get; set; }

    public List<string>? SessionIds { get; set; } = new List<string>();

    public int Attempts { get; set; } = 0;

    public DateTime? NextAttemptAt { get; set; }

    public DateTime? HiddenAt { get; set; }

    public DateTime? CompletedAt { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }
}
