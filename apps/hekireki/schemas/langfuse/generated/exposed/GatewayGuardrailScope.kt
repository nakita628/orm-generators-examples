package langfuse.models

enum class GatewayGuardrailScope(
    val dbName: String,
) {
    LAST_TURN("LAST_TURN"),
    ENTIRE_INPUT("ENTIRE_INPUT"),
    OUTPUT("OUTPUT"),
    LAST_TURN_AND_OUTPUT("LAST_TURN_AND_OUTPUT"),
    ENTIRE_INPUT_AND_OUTPUT("ENTIRE_INPUT_AND_OUTPUT"),
}
