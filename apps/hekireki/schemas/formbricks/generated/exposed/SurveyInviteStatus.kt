package formbricks.models

/** A survey invite's stored status (ADR 0115). Expired is not stored: it is read from `expiresAt`. */
enum class SurveyInviteStatus(
    val dbName: String,
) {
    CREATED("created"),
    OPENED("opened"),
    STARTED("started"),
    COMPLETED("completed"),
    REVOKED("revoked"),
}
