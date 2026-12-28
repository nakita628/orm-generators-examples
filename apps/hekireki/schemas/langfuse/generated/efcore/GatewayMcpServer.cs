#nullable enable

using System;
using System.Collections.Generic;

namespace Langfuse.Models;

public partial class GatewayMcpServer
{
    public string Id { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    public virtual Organization Organization { get; set; } = null!;

    public GatewayMcpServerType Type { get; set; } = GatewayMcpServerType.Remote;

    public string Name { get; set; } = null!;

    public string? Url { get; set; }

    public GatewayMcpAuthType AuthType { get; set; } = GatewayMcpAuthType.None;

    public string? AuthHeaderName { get; set; }

    public string? AuthHeaderPrefix { get; set; }

    public string? OauthConfig { get; set; }

    public string? EncryptedCredential { get; set; }

    public List<GatewayMcpCapability>? DisabledCapabilities { get; set; } = new List<GatewayMcpCapability>();

    public string? Instructions { get; set; }

    public string? VirtualSources { get; set; }

    public string? CreatedBy { get; set; }

    public virtual User? CreatedByUser { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public virtual ICollection<GatewayMcpUserCredential> UserCredentials { get; set; } = new List<GatewayMcpUserCredential>();
}
