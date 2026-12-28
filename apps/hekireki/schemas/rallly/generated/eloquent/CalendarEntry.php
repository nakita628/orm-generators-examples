<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * The copy of an event in its host's own calendar. The calendar provider
 * invites the guests from it.
 *
 * @property string $user_id Whose calendar it is in: the poll owner at booking, not whoever booked
 * @property string $provider_account_id The account rather than the connection, so an account that is disconnected and connected again can still remove the event
 * @property string $provider_event_id Chosen by Rallly before the request, so a repeated create cannot make a second event
 * @property string|null $time_zone Anchors a floating time, fixed at booking so the event matches the meeting
 * @property string|null $url Where the host opens it. Set once the provider confirmed the event
 * @property string|null $failure_reason Why it could not be created. Set means the guests got Rallly's invites
 * @property bool $notify_guests Whether the provider tells the guests when the event is removed
 * @property int $attempts Tries at removing it
 */
class CalendarEntry extends Model
{
    use PrismaDates;

    protected $table = 'calendar_entries';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'scheduled_event_id',
        'user_id',
        'provider',
        'provider_account_id',
        'provider_calendar_id',
        'provider_event_id',
        'time_zone',
        'url',
        'status',
        'failure_reason',
        'notify_guests',
        'attempts',
        'next_attempt_at',
        'claimed_at',
    ];

    protected $attributes = [
        'status' => 'pending',
        'notify_guests' => true,
        'attempts' => 0,
    ];

    protected $casts = [
        'status' => CalendarEntryStatus::class,
        'notify_guests' => 'boolean',
        'attempts' => 'integer',
        'next_attempt_at' => 'datetime',
        'claimed_at' => 'datetime',
    ];

    public function scheduledEvent(): BelongsTo
    {
        return $this->belongsTo(ScheduledEvent::class, 'scheduled_event_id');
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id');
    }
}