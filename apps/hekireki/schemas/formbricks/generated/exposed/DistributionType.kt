package formbricks.models

/** The kinds of distribution (`GLOSSARY.md`, "Distribution"). Only a `link` holds survey invites (ADR 0116). */
enum class DistributionType(
    val dbName: String,
) {
    LINK("link"),
    QR_CODE("qr_code"),
    SOCIAL_POST("social_post"),
    WEBSITE_EMBED("website_embed"),
    EMAIL_EMBED("email_embed"),
}
