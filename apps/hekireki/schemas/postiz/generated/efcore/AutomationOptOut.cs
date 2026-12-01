#nullable enable

using System;

namespace Postiz.Models;

public partial class AutomationOptOut
{
    public string Id { get; set; } = null!;

    public string Platform { get; set; } = null!;

    public string AccountId { get; set; } = null!;

    public string SenderId { get; set; } = null!;

    public DateTime CreatedAt { get; set; }
}
