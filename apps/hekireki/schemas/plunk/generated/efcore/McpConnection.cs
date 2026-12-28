#nullable enable

using System;
using System.Collections.Generic;

namespace Plunk.Models;

/// <summary>
/// An AI app a user signed in to Plunk from, and what they allowed it to do. Their own role in each
/// project still applies on top, and is checked on every request.
/// </summary>
public partial class McpConnection
{
    public string Id { get; set; } = null!;

    public string GrantId { get; set; } = null!;

    public virtual User User { get; set; } = null!;

    public string UserId { get; set; } = null!;

    public string ClientId { get; set; } = null!;

    public string ClientName { get; set; } = null!;

    /// <summary>
    /// allProjects includes projects the user joins or creates later. Otherwise only `projects`.
    /// </summary>
    public bool AllProjects { get; set; } = false;

    public virtual ICollection<McpConnectionProject> Projects { get; set; } = new List<McpConnectionProject>();

    public bool ReadOnly { get; set; } = false;

    public bool CanCreateProjects { get; set; } = false;

    public DateTime CreatedAt { get; set; }

    public DateTime? LastUsedAt { get; set; }

    public DateTime? RevokedAt { get; set; }
}
