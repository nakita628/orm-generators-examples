#nullable enable

namespace SuperProductivity.Models;

/// <summary>
/// Sign-up link the owner of a server without SMTP creates; see
/// src/private-install/private-install.store.ts. Redeeming deletes the row.
/// </summary>
public partial class Invite
{
    public string Id { get; set; } = null!;

    public string TokenHash { get; set; } = null!;

    public int CreatedBy { get; set; }

    public long CreatedAt { get; set; }

    public long ExpiresAt { get; set; }

    public virtual User User { get; set; } = null!;
}
