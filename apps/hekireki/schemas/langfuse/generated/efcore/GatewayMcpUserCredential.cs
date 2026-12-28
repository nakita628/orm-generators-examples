#nullable enable

using System;

namespace Langfuse.Models;

public partial class GatewayMcpUserCredential
{
    public string Id { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    public virtual Organization Organization { get; set; } = null!;

    public string ServerId { get; set; } = null!;

    public virtual GatewayMcpServer Server { get; set; } = null!;

    public string UserId { get; set; } = null!;

    public virtual User User { get; set; } = null!;

    public string EncryptedCredential { get; set; } = null!;

    public string? DisplaySecretKey { get; set; }

    public DateTime? ExpiresAt { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }
}
