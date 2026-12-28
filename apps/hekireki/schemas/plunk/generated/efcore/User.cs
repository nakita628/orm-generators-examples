#nullable enable

using System;
using System.Collections.Generic;

namespace Plunk.Models;

public partial class User
{
    public string Id { get; set; } = null!;

    public string Email { get; set; } = null!;

    public string? Password { get; set; }

    public AuthMethod Type { get; set; }

    public bool EmailVerified { get; set; } = false;

    public DateTime? TermsAcceptedAt { get; set; }

    public string? TermsVersion { get; set; }

    public virtual ICollection<Membership> Memberships { get; set; } = new List<Membership>();

    public virtual ICollection<MfaFactor> MfaFactors { get; set; } = new List<MfaFactor>();

    public virtual ICollection<MfaRecoveryCode> MfaRecoveryCodes { get; set; } = new List<MfaRecoveryCode>();

    public virtual ICollection<ApiKey> ApiKeysCreated { get; set; } = new List<ApiKey>();

    public virtual ICollection<ApiKey> ApiKeysRevoked { get; set; } = new List<ApiKey>();

    public virtual ICollection<McpConnection> McpConnections { get; set; } = new List<McpConnection>();

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }
}
