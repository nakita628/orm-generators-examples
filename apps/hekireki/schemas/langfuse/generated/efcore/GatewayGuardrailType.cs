#nullable enable

using NpgsqlTypes;

namespace Langfuse.Models;

public enum GatewayGuardrailType
{
    [PgName("REGEX")]
    Regex,

    [PgName("BEDROCK")]
    Bedrock,

    [PgName("OPENAI_MODERATION")]
    OpenaiModeration,

    [PgName("LAKERA")]
    Lakera,

    [PgName("DECISION_MODEL")]
    DecisionModel,
}
