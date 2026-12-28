#nullable enable

using System;

namespace Jitsu.Models;

public partial class DomainClaim
{
    public string Id { get; set; } = null!;

    public string WorkspaceId { get; set; } = null!;

    public string Domain { get; set; } = null!;

    public string Status { get; set; } = "pending";

    public DateTime? VerifiedAt { get; set; }

    public string? VerifiedVia { get; set; }

    public string? VerifiedValue { get; set; }

    public DateTime? LastCheckedAt { get; set; }

    public string? LastError { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }
}
