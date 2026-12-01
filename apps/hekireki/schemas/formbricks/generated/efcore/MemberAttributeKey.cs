#nullable enable

using System;
using System.Collections.Generic;

namespace Formbricks.Models;

/// <summary>
/// A Member attribute key (ENG-7468): one entry of an organization-wide list that Owners and Managers
/// define, such as Country. Dashboard Viewer access matches a Feedback Record field against a viewer's
/// values for a key. The built-in Email attribute is never stored: it is read from the login email.
///
/// @property key - The identifier used in Dashboard Viewer access and CSV columns. Never changes.
/// @property label - The name shown as a column and field label
/// </summary>
public partial class MemberAttributeKey
{
    public string Id { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public virtual Organization Organization { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    public string Key { get; set; } = null!;

    public string Label { get; set; } = null!;

    public string? Description { get; set; }

    public virtual ICollection<MemberAttributeValue> Values { get; set; } = new List<MemberAttributeValue>();

    public virtual ICollection<InviteAttributeValue> InviteValues { get; set; } = new List<InviteAttributeValue>();

    public virtual ICollection<FeedbackDirectoryViewerCondition> DashboardViewerAccess { get; set; } = new List<FeedbackDirectoryViewerCondition>();
}
