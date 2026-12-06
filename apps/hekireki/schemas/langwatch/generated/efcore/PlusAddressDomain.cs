#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// The email domains that allow plus-addressed sign-ups (ADR-221); organization owns it.
/// </summary>
public partial class PlusAddressDomain
{
    public string Id { get; set; } = null!;

    /// <summary>
    /// Lowercase ASCII, no leading `@` or dot, at least two labels.
    /// </summary>
    public string Domain { get; set; } = null!;

    public string? Reason { get; set; }

    /// <summary>
    /// The operator who allowed it, or who approved the agent that did; null for the seed.
    /// </summary>
    public string? AllowedById { get; set; }

    /// <summary>
    /// `ops` (the Ops screen), `agent` (an approved staff access session) or `seed` (migration).
    /// </summary>
    public string Via { get; set; } = "ops";

    /// <summary>
    /// The staff access request an agent's change ran under.
    /// </summary>
    public string? StaffAccessRequestId { get; set; }

    public DateTime CreatedAt { get; set; }
}
