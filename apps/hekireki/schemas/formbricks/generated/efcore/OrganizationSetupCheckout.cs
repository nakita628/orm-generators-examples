#nullable enable

using System;

namespace Formbricks.Models;

/// <summary>
/// A setup-mode Stripe Checkout session whose plan upgrade has been finalized (ENG-7090). The primary key
/// is the claim: finalizing inserts the row before it changes the card or the plan, so a second finalize
/// of the same session, concurrent or later, finds it taken and changes nothing.
///
/// @property checkoutSessionId - The Stripe Checkout session id (cs_...)
/// @property organizationId - The organization the session upgraded
/// </summary>
public partial class OrganizationSetupCheckout
{
    public string CheckoutSessionId { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    public virtual Organization Organization { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    /// <summary>
    /// The upgrade payment still waiting for 3D Secure, so a reload shows that step again instead of
    /// finalizing the session a second time.
    /// </summary>
    public string? PendingPaymentIntentId { get; set; }
}
