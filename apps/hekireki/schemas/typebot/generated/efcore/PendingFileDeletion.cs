#nullable enable

using System;

namespace Typebot.Models;

public partial class PendingFileDeletion
{
    public string Id { get; set; } = null!;

    public string WorkspaceId { get; set; } = null!;

    public string TypebotId { get; set; } = null!;

    public string ResultIds { get; set; } = null!;

    public bool DeleteBot { get; set; }

    public string? ExportVersion { get; set; }

    public string Stores { get; set; } = null!;

    public bool Recheck { get; set; } = false;

    public DateTime NextAttemptAt { get; set; }
}
