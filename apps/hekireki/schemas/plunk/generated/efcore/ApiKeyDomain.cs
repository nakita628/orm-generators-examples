#nullable enable

namespace Plunk.Models;

public partial class ApiKeyDomain
{
    public string ApiKeyId { get; set; } = null!;

    public virtual ApiKey ApiKey { get; set; } = null!;

    public string DomainId { get; set; } = null!;

    public virtual Domain Domain { get; set; } = null!;
}
