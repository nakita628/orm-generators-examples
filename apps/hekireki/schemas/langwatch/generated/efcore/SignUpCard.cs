#nullable enable

using System;
using System.Collections.Generic;

namespace LangWatch.Models;

/// <summary>
/// One person's card in #new-signups (ADR-228): the state it is drawn from, each event's personal
/// details, and its Slack message. Found by its inbox; swept at 90 days. Erasure tombstones the
/// row (no address, details or state left); what stays in Slack follows ADR-228's own cleanup
/// rules, not this row's. Platform-wide. Owned by the organization module.
/// </summary>
public partial class SignUpCard
{
    /// <summary>
    /// A random id, the card's aggregate id in the event log: nothing links it to a person once
    /// this row is erased.
    /// </summary>
    public string CardKey { get; set; } = null!;

    /// <summary>
    /// The inbox the card is found by (`cardInboxOf`): every alias of one inbox shares it.
    /// </summary>
    public string Inbox { get; set; } = null!;

    /// <summary>
    /// The first address seen for this inbox.
    /// </summary>
    public string Email { get; set; } = null!;

    /// <summary>
    /// Each event's personal details (address, company and organisation names), by event key.
    /// </summary>
    public string Details { get; set; } = "{}";

    /// <summary>
    /// The card lane's fold: verdict, chips, thread lines, applied keys, announcement. Null until then.
    /// </summary>
    public string? State { get; set; }

    /// <summary>
    /// The verdict word, beside the state, for the flood count and the digest.
    /// </summary>
    public string? Verdict { get; set; }

    /// <summary>
    /// null not shown yet, `held` for the flood digest, `digest`, or `card` shown.
    /// </summary>
    public string? Announcement { get; set; }

    /// <summary>
    /// Live card: every account linked to its inbox. Tombstone or account marker: the accounts it
    /// refuses (ADR-228 v4 bot review).
    /// </summary>
    public List<string>? UserIds { get; set; } = new List<string>();

    /// <summary>
    /// Event keys whose thread line Slack has.
    /// </summary>
    public List<string>? PostedLineKeys { get; set; }

    /// <summary>
    /// Line keys of an erased account scrubbed from a live card, for its lane to delete in Slack.
    /// </summary>
    public List<string>? ScrubbedLineKeys { get; set; } = new List<string>();

    /// <summary>
    /// Counts scrubs of an erased account: a lane's save from before one fails and is retried.
    /// </summary>
    public int Scrubs { get; set; } = 0;

    /// <summary>
    /// The line being posted when a run stopped; looked up in the thread before it is posted again.
    /// </summary>
    public string? PendingLineKey { get; set; }

    public string? SlackChannel { get; set; }

    public string? SlackTs { get; set; }

    /// <summary>
    /// Set when the person was erased: the row is a tombstone (no address, no details) that stops a
    /// late event recreating the card, until the 90-day sweep.
    /// </summary>
    public DateTime? ErasedAt { get; set; }

    /// <summary>
    /// When the card last turned shown or held; the flood counts refusals by it.
    /// </summary>
    public DateTime? AnnouncedAt { get; set; }

    /// <summary>
    /// Events whose send failed in their request, by event key: the digest run sends them again.
    /// </summary>
    public string? Unsent { get; set; }

    /// <summary>
    /// On a tombstone: the message key and attempt time of a post whose id was never saved, so a
    /// retried lane can find that message and delete it.
    /// </summary>
    public string? ErasedPost { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }
}
