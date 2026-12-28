#nullable enable

using System;
using System.Collections.Generic;

namespace Teable.Models;

public partial class TableTrash
{
    public virtual ICollection<RecordTrashMember> Members { get; set; } = new List<RecordTrashMember>();

    public string Id { get; set; } = null!;

    public string TableId { get; set; } = null!;

    public string ResourceType { get; set; } = null!;

    public string Snapshot { get; set; } = null!;

    public DateTime CreatedTime { get; set; }

    public string CreatedBy { get; set; } = null!;
}
