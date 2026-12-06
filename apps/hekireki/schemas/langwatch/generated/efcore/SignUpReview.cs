#nullable enable

using System;

namespace LangWatch.Models;

/// <summary>
/// Whether one account waits on sign-up review (ADR-223 decision 3): held from the doors that
/// spend, mint a credential or send to a URL until accepted. Ids only, so it outlives the attempt
/// sweep; deleted when the account is erased. Platform-wide. Owned by the organization module.
/// </summary>
public partial class SignUpReview
{
    public string UserId { get; set; } = null!;

    /// <summary>
    /// The screening that decided it: at sign-up, or at the account's first gated door.
    /// </summary>
    public string ScreeningId { get; set; } = null!;

    /// <summary>
    /// That screening's verdict: allow, unsure or refuse.
    /// </summary>
    public string Decision { get; set; } = null!;

    public bool UnderReview { get; set; }

    /// <summary>
    /// When an operator or an agent accepted it; null while it waits or when it never waited.
    /// </summary>
    public DateTime? SettledAt { get; set; }

    public DateTime CreatedAt { get; set; }
}
