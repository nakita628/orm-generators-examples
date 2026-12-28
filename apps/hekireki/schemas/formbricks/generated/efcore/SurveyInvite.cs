#nullable enable

using System;

namespace Formbricks.Models;

/// <summary>
/// One entry to a link survey that is answered once (`GLOSSARY.md`, "Survey invite"; ADRs 0091, 0092).
/// Its link carries a random token and nothing else.
///
/// The `survey_invite_status` trigger writes `status` from the timestamps on every insert and update, in
/// the statement that changes them (ADR 0115), so no writer sets it, the previous release's pods included.
/// The same trigger gives an invite inserted without a distribution its survey's Survey link.
///
/// @property tokenHash - SHA-256 of the token, what an open finds the invite by
/// @property tokenEncrypted - the token encrypted with ENCRYPTION_KEY, so the same link can be returned again
/// @property embeddedData - the invite's Embedded Data, keyed by field name
/// @property externalReference - the caller's own ID for the occasion; at most one invite per survey
/// </summary>
public partial class SurveyInvite
{
    public string Id { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public virtual Survey Survey { get; set; } = null!;

    public string SurveyId { get; set; } = null!;

    public virtual Workspace Workspace { get; set; } = null!;

    public string WorkspaceId { get; set; } = null!;

    public string TokenHash { get; set; } = null!;

    public string TokenEncrypted { get; set; } = null!;

    /// <summary>
    /// [SurveyInviteEmbeddedData]
    /// </summary>
    public string EmbeddedData { get; set; } = "{}";

    public virtual Contact? Contact { get; set; }

    public string? ContactId { get; set; }

    public string? ExternalReference { get; set; }

    public DateTime? ExpiresAt { get; set; }

    public DateTime? OpenedAt { get; set; }

    public DateTime? StartedAt { get; set; }

    public DateTime? CompletedAt { get; set; }

    public DateTime? RevokedAt { get; set; }

    public SurveyInviteStatus Status { get; set; } = SurveyInviteStatus.Created;

    public SurveyInviteSource Source { get; set; }

    public virtual Workflow? Workflow { get; set; }

    public string? WorkflowId { get; set; }

    public virtual Response? Response { get; set; }

    /// <summary>
    /// The Link the invite belongs to (ADR 0116). Nullable for this release only: the previous release's
    /// pods insert invites without one, and the trigger gives them the Survey link.
    /// </summary>
    public virtual Distribution? Distribution { get; set; }

    public string? DistributionId { get; set; }
}
