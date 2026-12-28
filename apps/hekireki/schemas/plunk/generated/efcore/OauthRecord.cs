#nullable enable

using System;

namespace Plunk.Models;

/// <summary>
/// What the OAuth server behind the hosted MCP endpoint stores: clients, grants, codes and tokens.
/// `id` is "&lt;model&gt;:&lt;sha256 of the token or id&gt;", so a copy of this table contains no usable token.
/// </summary>
public partial class OauthRecord
{
    public string Id { get; set; } = null!;

    public string Model { get; set; } = null!;

    public string Payload { get; set; } = null!;

    public string? GrantId { get; set; }

    public DateTime? ExpiresAt { get; set; }

    public DateTime? ConsumedAt { get; set; }

    public DateTime CreatedAt { get; set; }
}
