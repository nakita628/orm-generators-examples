#nullable enable

using System;

namespace LangWatch.Models;

public partial class StoredObjectOwner
{
    public string TenantId { get; set; } = null!;

    public string ObjectId { get; set; } = null!;

    public string OwnerKind { get; set; } = null!;

    public string OwnerId { get; set; } = null!;

    public DateTime? RetainUntil { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }
}
