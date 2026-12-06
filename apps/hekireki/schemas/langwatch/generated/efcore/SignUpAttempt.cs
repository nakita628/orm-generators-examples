#nullable enable

using System;
using System.Collections.Generic;

namespace LangWatch.Models;

/// <summary>
/// One sign-up screening's personal details and verdict (ADR-223), by the screening id the
/// SignUpScreened fact carries; the fact holds ids and enums only. Platform-wide: written before
/// any tenant exists. Owned by the organization module.
/// </summary>
public partial class SignUpAttempt
{
    public string ScreeningId { get; set; } = null!;

    /// <summary>
    /// Trimmed and lowercased.
    /// </summary>
    public string Email { get; set; } = null!;

    public string? Name { get; set; }

    /// <summary>
    /// `social`, `passkey`, `email`, `existing` or `company`.
    /// </summary>
    public string Door { get; set; } = null!;

    /// <summary>
    /// `allow`, `refuse` or `unsure`: what the screening decided, refused or not.
    /// </summary>
    public string Decision { get; set; } = null!;

    /// <summary>
    /// `let_in`, `hard_rule`, `series`, `score` or `model`.
    /// </summary>
    public string DecidedBy { get; set; } = null!;

    public List<string>? SignalIds { get; set; }

    public bool UnderReview { get; set; } = false;

    /// <summary>
    /// The account the door wrote after this screening; null until it is written.
    /// </summary>
    public string? UserId { get; set; }

    /// <summary>
    /// How #new-signups heard of it: `card`, `held` for the flood digest, or `digest`; null until then.
    /// </summary>
    public string? Announcement { get; set; }

    /// <summary>
    /// How staff settled it: `accepted` or `switched_off`; null while open.
    /// </summary>
    public string? Review { get; set; }

    /// <summary>
    /// The company created or renamed, on the `company` door only (ADR-223 decision 8).
    /// </summary>
    public string? CompanyName { get; set; }

    /// <summary>
    /// The company name folded with each run of digits read as `#`: what a series check matches on.
    /// </summary>
    public string? CompanySeriesKey { get; set; }

    /// <summary>
    /// The company name folded the same way, digits kept: the same name is no look-alike of itself.
    /// </summary>
    public string? CompanyFoldedName { get; set; }

    /// <summary>
    /// `allow`, `refuse` or `unsure`: the other layers' verdict where an enforcing decision model gave
    /// none, which the runner gate reads; null otherwise (ADR-223).
    /// </summary>
    public string? RunnerDecision { get; set; }

    public DateTime CreatedAt { get; set; }
}
