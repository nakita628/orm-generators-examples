#nullable enable

namespace SuperProductivity.Models;

/// <summary>
/// The owner of a server without SMTP: at most one row (the CHECK on
/// `singleton` lives in the migration). Set at owner setup or by
/// scripts/set-owner.ts; deleting the owner's account empties it.
/// </summary>
public partial class InstallOwner
{
    public bool Singleton { get; set; } = true;

    public int UserId { get; set; }

    public virtual User User { get; set; } = null!;
}
