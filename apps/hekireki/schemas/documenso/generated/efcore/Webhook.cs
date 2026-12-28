#nullable enable

using System;
using System.Collections.Generic;

namespace Documenso.Models;

public partial class Webhook
{
    public string Id { get; set; } = null!;

    public string WebhookUrl { get; set; } = null!;

    /// <summary>
    /// 1 sends the legacy payload with the raw secret header. 2 sends signed Standard Webhooks requests.
    /// </summary>
    public int Version { get; set; } = 1;

    /// <summary>
    /// Version 1 subscriptions.
    /// </summary>
    public List<WebhookTriggerEvents>? EventTriggers { get; set; }

    /// <summary>
    /// Version 2 subscriptions, as dot-delimited event types such as `recipient.external_2fa_requested`.
    /// </summary>
    public List<string>? Events { get; set; } = new List<string>();

    public string? Secret { get; set; }

    public bool Enabled { get; set; } = true;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public int UserId { get; set; }

    public virtual User User { get; set; } = null!;

    public int TeamId { get; set; }

    public virtual Team Team { get; set; } = null!;

    public virtual ICollection<WebhookCall> WebhookCalls { get; set; } = new List<WebhookCall>();
}
