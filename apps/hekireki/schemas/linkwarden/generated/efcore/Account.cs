#nullable enable

using System;

namespace Linkwarden.Models;

public partial class Account
{
    public string Id { get; set; } = null!;

    public int UserId { get; set; }

    public string Type { get; set; } = "oauth";

    public string Provider { get; set; } = null!;

    public string ProviderAccountId { get; set; } = null!;

    public string? RefreshToken { get; set; }

    public string? AccessToken { get; set; }

    public string? Scope { get; set; }

    public string? IdToken { get; set; }

    public DateTime? AccessTokenExpiresAt { get; set; }

    public DateTime? RefreshTokenExpiresAt { get; set; }

    public string? Password { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public virtual User User { get; set; } = null!;
}
