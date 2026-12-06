#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// A sign-up email domain a platform operator banned (ADR-218): it and every subdomain are refused
/// at sign-up as a throwaway address. Platform-wide; owned by the organization module.
/// </summary>
public partial class BannedEmailDomain
{
    public string Id { get; set; } = null!;

    /// <summary>
    /// Lowercase, no leading `@` or dot, at least two labels.
    /// </summary>
    public string Domain { get; set; } = null!;

    public string? Reason { get; set; }

    /// <summary>
    /// The operator who banned it, or who approved the agent that did.
    /// </summary>
    public string BannedById { get; set; } = null!;

    /// <summary>
    /// `ops` (the Ops screen) or `agent` (an approved staff access session).
    /// </summary>
    public string Via { get; set; } = "ops";

    /// <summary>
    /// The staff access request an agent's ban ran under.
    /// </summary>
    public string? StaffAccessRequestId { get; set; }

    public DateTime CreatedAt { get; set; }
}
