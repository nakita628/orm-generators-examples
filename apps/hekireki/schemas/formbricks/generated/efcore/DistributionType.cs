#nullable enable

using NpgsqlTypes;

namespace Formbricks.Models;

/// <summary>
/// The kinds of distribution (`GLOSSARY.md`, "Distribution"). Only a `link` holds survey invites (ADR 0116).
/// </summary>
public enum DistributionType
{
    [PgName("link")]
    Link,

    [PgName("qr_code")]
    QrCode,

    [PgName("social_post")]
    SocialPost,

    [PgName("website_embed")]
    WebsiteEmbed,

    [PgName("email_embed")]
    EmailEmbed,
}
