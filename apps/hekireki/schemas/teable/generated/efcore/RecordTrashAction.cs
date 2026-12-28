#nullable enable

using System;

namespace Teable.Models;

public partial class RecordTrashAction
{
    public string TableId { get; set; } = null!;

    public string Id { get; set; } = null!;

    public long Sequence { get; set; }

    public string Kind { get; set; } = null!;

    public string ActorId { get; set; } = null!;

    public string? WindowId { get; set; }

    public string State { get; set; } = null!;

    public string? Fence { get; set; }

    public DateTime? LeaseUntil { get; set; }

    public DateTime? FinishedAt { get; set; }

    public string? Result { get; set; }
}
