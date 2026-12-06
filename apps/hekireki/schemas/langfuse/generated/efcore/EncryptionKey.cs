#nullable enable

using System;

namespace Langfuse.Models;

public partial class EncryptionKey
{
    public string Id { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public int Version { get; set; }

    public byte[] WrappedKey { get; set; } = null!;

    public string Provider { get; set; } = null!;

    public string KekRef { get; set; } = null!;

    public EncryptionKeyStatus Status { get; set; } = EncryptionKeyStatus.Active;
}
