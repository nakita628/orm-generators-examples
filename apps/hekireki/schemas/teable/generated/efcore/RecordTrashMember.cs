#nullable enable

using System;

namespace Teable.Models;

public partial class RecordTrashMember
{
    public string OperationId { get; set; } = null!;

    public string RecordId { get; set; } = null!;

    public string TableId { get; set; } = null!;

    public DateTime CreatedTime { get; set; }

    public virtual TableTrash Operation { get; set; } = null!;
}
