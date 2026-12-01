#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// A single-use WebAuthn challenge staff access issued to one person, for one purpose.
/// </summary>
public partial class StaffAccessChallenge
{
    public string Id { get; set; } = null!;

    public string UserId { get; set; } = null!;

    public string Purpose { get; set; } = null!;

    public string Challenge { get; set; } = null!;

    public DateTime ExpiresAt { get; set; }

    public DateTime? UsedAt { get; set; }

    public DateTime CreatedAt { get; set; }
}
