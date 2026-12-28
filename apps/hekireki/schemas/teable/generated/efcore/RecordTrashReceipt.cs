#nullable enable

using System;

namespace Teable.Models;

public partial class RecordTrashReceipt
{
    public string TableId { get; set; } = null!;

    public string ActionId { get; set; } = null!;

    public string DeletionId { get; set; } = null!;

    public string RecordId { get; set; } = null!;

    public string Outcome { get; set; } = null!;

    public DateTime CreatedTime { get; set; }
}
