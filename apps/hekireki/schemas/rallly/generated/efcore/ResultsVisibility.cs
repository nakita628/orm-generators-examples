#nullable enable

using NpgsqlTypes;

namespace Rallly.Models;

/// <summary>
/// When participants can see how many votes each option has.
/// </summary>
public enum ResultsVisibility
{
    [PgName("always")]
    Always,

    [PgName("afterResponse")]
    AfterResponse,

    [PgName("never")]
    Never,
}
