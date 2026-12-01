#nullable enable

using System;
using System.Collections.Generic;

namespace Postiz.Models;

public partial class Automation
{
    public string Id { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    public string Name { get; set; } = null!;

    public string Platform { get; set; } = null!;

    public string Data { get; set; } = null!;

    public List<string>? Channels { get; set; } = new List<string>();

    public bool Activated { get; set; } = true;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public DateTime? DeletedAt { get; set; }

    public virtual Organization Organization { get; set; } = null!;

    public virtual ICollection<AutomationRun> Runs { get; set; } = new List<AutomationRun>();
}
