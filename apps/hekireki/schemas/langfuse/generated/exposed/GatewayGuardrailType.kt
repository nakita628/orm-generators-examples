package langfuse.models

enum class GatewayGuardrailType(
    val dbName: String,
) {
    REGEX("REGEX"),
    BEDROCK("BEDROCK"),
    OPENAI_MODERATION("OPENAI_MODERATION"),
    LAKERA("LAKERA"),
    DECISION_MODEL("DECISION_MODEL"),
}
