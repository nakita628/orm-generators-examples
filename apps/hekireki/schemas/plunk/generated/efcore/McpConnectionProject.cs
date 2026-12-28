#nullable enable

namespace Plunk.Models;

public partial class McpConnectionProject
{
    public string ConnectionId { get; set; } = null!;

    public virtual McpConnection Connection { get; set; } = null!;

    public string ProjectId { get; set; } = null!;

    public virtual Project Project { get; set; } = null!;
}
