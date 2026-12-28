#nullable enable

using System;

namespace Rallly.Models;

public partial class ScheduledEventInvite
{
    public string Id { get; set; } = null!;

    public string Uid { get; set; } = null!;

    /// <summary>
    /// Per registration link: grants access to this registration without a session. App minted at creation, CSPRNG alphanumeric ≥32 chars (nanoid customAlphabet), never a DB default so a code path that forgets to mint is caught. Rows that predate minting were backfilled with gen_random_uuid() hex
    /// </summary>
    public string Token { get; set; } = null!;

    public string ScheduledEventId { get; set; } = null!;

    public string InviteeName { get; set; } = null!;

    public string InviteeEmail { get; set; } = null!;

    public string? InviteeId { get; set; }

    public string? InviteeTimeZone { get; set; }

    public string? InviteeLocale { get; set; }

    /// <summary>
    /// The host chose to invite this person when booking. An event has an invite for every participant with an email, including those the host left out, so only these may be named to other guests or added to a calendar event
    /// </summary>
    public bool OnGuestList { get; set; } = false;

    public ScheduledEventInviteStatus Status { get; set; } = ScheduledEventInviteStatus.Pending;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public virtual ScheduledEvent ScheduledEvent { get; set; } = null!;

    public virtual User? User { get; set; }
}
