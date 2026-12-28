#nullable enable

using System;

namespace Rallly.Models;

/// <summary>
/// The copy of an event in its host's own calendar. The calendar provider
/// invites the guests from it.
/// </summary>
public partial class CalendarEntry
{
    public string Id { get; set; } = null!;

    public string ScheduledEventId { get; set; } = null!;

    /// <summary>
    /// Whose calendar it is in: the poll owner at booking, not whoever booked
    /// </summary>
    public string UserId { get; set; } = null!;

    public string Provider { get; set; } = null!;

    /// <summary>
    /// The account rather than the connection, so an account that is disconnected and connected again can still remove the event
    /// </summary>
    public string ProviderAccountId { get; set; } = null!;

    public string ProviderCalendarId { get; set; } = null!;

    /// <summary>
    /// Chosen by Rallly before the request, so a repeated create cannot make a second event
    /// </summary>
    public string ProviderEventId { get; set; } = null!;

    /// <summary>
    /// Anchors a floating time, fixed at booking so the event matches the meeting
    /// </summary>
    public string? TimeZone { get; set; }

    /// <summary>
    /// Where the host opens it. Set once the provider confirmed the event
    /// </summary>
    public string? Url { get; set; }

    public CalendarEntryStatus Status { get; set; } = CalendarEntryStatus.Pending;

    /// <summary>
    /// Why it could not be created. Set means the guests got Rallly's invites
    /// </summary>
    public string? FailureReason { get; set; }

    /// <summary>
    /// Whether the provider tells the guests when the event is removed
    /// </summary>
    public bool NotifyGuests { get; set; } = true;

    /// <summary>
    /// Tries at removing it
    /// </summary>
    public int Attempts { get; set; } = 0;

    public DateTime? NextAttemptAt { get; set; }

    public DateTime? ClaimedAt { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public virtual ScheduledEvent ScheduledEvent { get; set; } = null!;

    public virtual User User { get; set; } = null!;
}
