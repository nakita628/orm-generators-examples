package formbricks.models

/** Who may answer through a distribution's own link. Invite links answer either way (ADR 0116). */
enum class DistributionAccess(
    val dbName: String,
) {
    ANYONE("anyone"),
    INVITE_ONLY("invite_only"),
}
