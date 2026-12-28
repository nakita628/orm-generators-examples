package langfuse.models

enum class GatewayGuardrailTarget(
    val dbName: String,
) {
    LAST_TURN("LAST_TURN"),
    ENTIRE_INPUT("ENTIRE_INPUT"),
    OUTPUT("OUTPUT"),
    TOOL_CALL_ARGUMENTS("TOOL_CALL_ARGUMENTS"),
    TOOL_CALL_RESULTS("TOOL_CALL_RESULTS"),
}
