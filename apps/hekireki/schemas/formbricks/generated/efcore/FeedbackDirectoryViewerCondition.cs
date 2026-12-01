#nullable enable

using System;

namespace Formbricks.Models;

/// <summary>
/// One condition of a Feedback Dataset's Dashboard Viewer access: the record field `field` equals one of
/// the viewer's values for the Member attribute (ADR-0061). `field` names a string field of the Feedback
/// Record itself or an embedded-data key. A key in use cannot be deleted (`onDelete: Restrict`).
///
/// @property field - A Feedback Record string field id, or `ed:&lt;key&gt;` for an embedded-data key
/// @property attributeKey - The Member attribute matched against; null means the built-in Email
/// </summary>
public partial class FeedbackDirectoryViewerCondition
{
    public string Id { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public virtual FeedbackDirectory FeedbackDirectory { get; set; } = null!;

    public string FeedbackDirectoryId { get; set; } = null!;

    public string Field { get; set; } = null!;

    public virtual MemberAttributeKey? AttributeKey { get; set; }

    public string? AttributeKeyId { get; set; }

    public int Order { get; set; } = 0;
}
