#nullable enable

using System;

namespace Formbricks.Models;

/// <summary>
/// A survey's one preview link (`GLOSSARY.md`, "Preview link"; ADR 0120). The row is made the first time the
/// link is turned on; a survey without one has its link off. A table of its own, so no read, copy or export
/// of a survey carries the token.
///
/// @property enabled - Whether the link is on. Turning it off keeps the token for the next time
/// @property tokenHash - SHA-256 of the token, what an open finds the survey by
/// @property tokenEncrypted - the token encrypted with ENCRYPTION_KEY, so the same link can be returned again
/// </summary>
public partial class SurveyPreviewLink
{
    public virtual Survey Survey { get; set; } = null!;

    public string SurveyId { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public bool Enabled { get; set; }

    public string TokenHash { get; set; } = null!;

    public string TokenEncrypted { get; set; } = null!;
}
