package triggerdev.models

enum class RunQueuePlacementReason(
    val dbName: String,
) {
    ENV_PIN("ENV_PIN"),
    ORG_PIN("ORG_PIN"),
    REBALANCE("REBALANCE"),
    DEFAULT_RULE("DEFAULT_RULE"),
}
