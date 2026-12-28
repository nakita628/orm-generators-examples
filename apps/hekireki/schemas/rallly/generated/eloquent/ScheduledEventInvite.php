<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * @property string $token Per registration link: grants access to this registration without a session. App minted at creation, CSPRNG alphanumeric ≥32 chars (nanoid customAlphabet), never a DB default so a code path that forgets to mint is caught. Rows that predate minting were backfilled with gen_random_uuid() hex
 * @property bool $on_guest_list The host chose to invite this person when booking. An event has an invite for every participant with an email, including those the host left out, so only these may be named to other guests or added to a calendar event
 */
class ScheduledEventInvite extends Model
{
    use PrismaDates;

    protected $table = 'scheduled_event_invites';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'uid',
        'token',
        'scheduled_event_id',
        'invitee_name',
        'invitee_email',
        'invitee_id',
        'invitee_time_zone',
        'invitee_locale',
        'on_guest_list',
        'status',
    ];

    protected $attributes = [
        'on_guest_list' => false,
        'status' => 'pending',
    ];

    protected $casts = [
        'on_guest_list' => 'boolean',
        'status' => ScheduledEventInviteStatus::class,
    ];

    public function scheduledEvent(): BelongsTo
    {
        return $this->belongsTo(ScheduledEvent::class, 'scheduled_event_id');
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'invitee_id');
    }
}