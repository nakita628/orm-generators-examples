#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// A hostname an organization bound to one of its own private endpoints (ADR-203). The endpoint
/// is a plain column: the owning service removes the bindings with the endpoint.
/// </summary>
public partial class PrivateModelEndpointBinding
{
    public string Id { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    public string EndpointId { get; set; } = null!;

    public string Hostname { get; set; } = null!;

    public string? CreatedById { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }
}
