#nullable enable

using System;

namespace Documenso.Models;

public partial class WebhookCall
{
    public string Id { get; set; } = null!;

    public WebhookCallStatus Status { get; set; }

    public string Url { get; set; } = null!;

    /// <summary>
    /// Version 1 calls only.
    /// </summary>
    public WebhookTriggerEvents? Event { get; set; }

    /// <summary>
    /// Version 2 calls only, such as `recipient.external_2fa_requested`.
    /// </summary>
    public string? EventType { get; set; }

    /// <summary>
    /// Version 2 calls only. The `id` of the event, sent in the `webhook-id` header.
    /// </summary>
    public string? EventId { get; set; }

    public string RequestBody { get; set; } = null!;

    public int ResponseCode { get; set; }

    public string? ResponseHeaders { get; set; }

    public string? ResponseBody { get; set; }

    public DateTime CreatedAt { get; set; }

    public string WebhookId { get; set; } = null!;

    public virtual Webhook Webhook { get; set; } = null!;
}
