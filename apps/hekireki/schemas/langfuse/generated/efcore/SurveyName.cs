#nullable enable

using NpgsqlTypes;

namespace Langfuse.Models;

public enum SurveyName
{
    [PgName("org_onboarding")]
    OrgOnboarding,

    [PgName("user_onboarding")]
    UserOnboarding,

    [PgName("org_cancellation")]
    OrgCancellation,
}
