#nullable enable

using System;
using System.Collections.Generic;

namespace Langfuse.Models;

public partial class HaloAutomation
{
    public string Id { get; set; } = null!;

    public string ProjectId { get; set; } = null!;

    public virtual Project Project { get; set; } = null!;

    public string? CreatedByUserId { get; set; }

    public virtual User? Creator { get; set; }

    public string Name { get; set; } = null!;

    public string Instruction { get; set; } = null!;

    public virtual ICollection<HaloAutomationTrigger> Triggers { get; set; } = new List<HaloAutomationTrigger>();

    public DateTime ScheduleCursor { get; set; }

    public DateTime? PausedAt { get; set; }

    public DateTime? DeletedAt { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public virtual ICollection<HaloAutomationRun> Runs { get; set; } = new List<HaloAutomationRun>();
}
