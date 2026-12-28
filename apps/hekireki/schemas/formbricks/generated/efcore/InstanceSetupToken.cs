#nullable enable

using System;

namespace Formbricks.Models;

/// <summary>
/// Singleton row holding the generated setup token of an instance that has not been set up yet (ENG-7531).
///
/// The first replica to boot inserts it and the others read it, so all of them print and accept the same
/// token. Encrypted with `ENCRYPTION_KEY`. Deleted in the transaction that writes {@link InstanceSetup};
/// it can't be a column there, because the existence of that row means setup is done. Unused when the
/// operator sets `SETUP_TOKEN`.
/// </summary>
public partial class InstanceSetupToken
{
    public string Id { get; set; } = "instance";

    public string EncryptedToken { get; set; } = null!;

    public DateTime CreatedAt { get; set; }
}
