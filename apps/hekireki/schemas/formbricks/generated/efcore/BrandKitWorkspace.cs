#nullable enable

namespace Formbricks.Models;

/// <summary>
/// A workspace a brand kit with `workspaces` availability is available in.
/// </summary>
public partial class BrandKitWorkspace
{
    public string BrandKitId { get; set; } = null!;

    public virtual BrandKit BrandKit { get; set; } = null!;

    public string WorkspaceId { get; set; } = null!;

    public virtual Workspace Workspace { get; set; } = null!;
}
