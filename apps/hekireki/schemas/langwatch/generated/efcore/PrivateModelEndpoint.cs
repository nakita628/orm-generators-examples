#nullable enable

using System;
using System.Collections.Generic;

namespace LangWatch.Models;

/// <summary>
/// A private endpoint staff registered for one organization (ADR-203): the exact addresses of a
/// PrivateLink endpoint's interfaces and the one port it serves. Owned by model-provider.
/// </summary>
public partial class PrivateModelEndpoint
{
    public string Id { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    public string Name { get; set; } = null!;

    public string Region { get; set; } = null!;

    public List<string>? Addresses { get; set; }

    public int Port { get; set; }

    public string? CreatedById { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }
}
