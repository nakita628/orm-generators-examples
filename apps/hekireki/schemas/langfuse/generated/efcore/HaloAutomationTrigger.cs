#nullable enable

namespace Langfuse.Models;

public partial class HaloAutomationTrigger
{
    public string Id { get; set; } = null!;

    public string AutomationId { get; set; } = null!;

    public virtual HaloAutomation Automation { get; set; } = null!;

    public HaloAutomationTriggerType Type { get; set; }

    public int Position { get; set; }

    public string Cron { get; set; } = null!;

    public string TimeZone { get; set; } = null!;
}
