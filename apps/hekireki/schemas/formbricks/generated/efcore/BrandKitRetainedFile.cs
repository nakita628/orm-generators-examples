#nullable enable

namespace Formbricks.Models;

/// <summary>
/// A public file a deleted workspace left in storage because a kit still showed it. The storage route
/// serves it for the kit by this key, so it never scans kits per request.
/// </summary>
public partial class BrandKitRetainedFile
{
    /// <summary>
    /// The object key as the storage route reads it: `{workspace or environment id}/public/{file name}`.
    /// </summary>
    public string StorageKey { get; set; } = null!;

    public string BrandKitId { get; set; } = null!;

    public virtual BrandKit BrandKit { get; set; } = null!;
}
