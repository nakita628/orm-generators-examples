#nullable enable

using System;
using System.Collections.Generic;

namespace Rallly.Models;

public partial class Poll
{
    public string Id { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public DateTime? Deadline { get; set; }

    public string Title { get; set; } = null!;

    public string? Description { get; set; }

    public string? Location { get; set; }

    /// <summary>
    /// What the organizer asked for: a provider to mint a link with at
    /// finalize ("zoom" | "meet" | "teams" | "webex"), or a link they pasted
    /// themselves.
    /// </summary>
    public string? Conferencing { get; set; }

    public string? UserId { get; set; }

    /// <summary>
    /// Unverified address a guest gave when creating the poll. Whoever logs in
    /// with it can add the poll to their account; never shown or emailed.
    /// </summary>
    public string? RecoveryEmail { get; set; }

    /// <summary>
    /// Zone the times were entered in. Null for date polls and legacy floating polls.
    /// </summary>
    public string? TimeZone { get; set; }

    /// <summary>
    /// set: every viewer starts in this zone; null: each viewer's own zone.
    /// </summary>
    public string? DisplayTimeZone { get; set; }

    /// <summary>
    /// Legacy time polls whose options are wall times stored as UTC; temporary,
    /// dropped once none remain.
    /// </summary>
    public bool Floating { get; set; } = false;

    public PollStatus Status { get; set; } = PollStatus.Open;

    public PollClosedReason? ClosedReason { get; set; }

    public PollKind Kind { get; set; } = PollKind.Date;

    public bool Deleted { get; set; } = false;

    public DateTime? DeletedAt { get; set; }

    public string? EventId { get; set; }

    public string? ScheduledEventId { get; set; }

    public bool HideParticipants { get; set; } = false;

    /// <summary>
    /// Superseded by resultsVisibility and written alongside it until the code
    /// that reads only this column is gone. Always true unless results are
    /// always visible, so read the pair through getResultsVisibility.
    /// </summary>
    public bool HideScores { get; set; } = false;

    public ResultsVisibility ResultsVisibility { get; set; } = ResultsVisibility.Always;

    public bool DisableComments { get; set; } = true;

    public bool RequireParticipantEmail { get; set; } = false;

    /// <summary>
    /// Whether participants may cast the tentative "if need be" vote. Positive
    /// flag so a future vote-type expansion adds columns rather than inverting a
    /// negative. Turning it off only blocks new tentative votes; existing ones
    /// are kept and stay visible.
    /// </summary>
    public bool AllowTentativeVotes { get; set; } = true;

    public bool Muted { get; set; } = false;

    public virtual User? User { get; set; }

    public virtual ScheduledEvent? ScheduledEvent { get; set; }

    public virtual ICollection<Option> Options { get; set; } = new List<Option>();

    public virtual ICollection<Participant> Participants { get; set; } = new List<Participant>();

    public virtual ICollection<Comment> Comments { get; set; } = new List<Comment>();

    public virtual ICollection<Vote> Votes { get; set; } = new List<Vote>();

    public virtual ICollection<PollInvite> Invites { get; set; } = new List<PollInvite>();

    public virtual ICollection<PollActivity> Activities { get; set; } = new List<PollActivity>();

    public virtual Space? Space { get; set; }

    public string? SpaceId { get; set; }
}
