package formbricks.models

/**
 * draft → active (publish); active ⇄ paused; active or paused → archived; archived → paused (unarchive).
 * A draft is deleted, not archived.
 */
enum class DistributionStatus(
    val dbName: String,
) {
    DRAFT("draft"),
    ACTIVE("active"),
    PAUSED("paused"),
    ARCHIVED("archived"),
}
