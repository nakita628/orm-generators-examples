<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/**
 * @property mixed $conferencing What the organizer asked for: a provider to mint a link with at
 * finalize ("zoom" | "meet" | "teams" | "webex"), or a link they pasted
 * themselves.
 * @property string|null $recovery_email Unverified address a guest gave when creating the poll. Whoever logs in
 * with it can add the poll to their account; never shown or emailed.
 * @property string|null $time_zone Zone the times were entered in. Null for date polls and legacy floating polls.
 * @property string|null $display_time_zone set: every viewer starts in this zone; null: each viewer's own zone.
 * @property bool $floating Legacy time polls whose options are wall times stored as UTC; temporary,
 * dropped once none remain.
 * @property bool $hide_scores Superseded by resultsVisibility and written alongside it until the code
 * that reads only this column is gone. Always true unless results are
 * always visible, so read the pair through getResultsVisibility.
 * @property bool $allow_tentative_votes Whether participants may cast the tentative "if need be" vote. Positive
 * flag so a future vote-type expansion adds columns rather than inverting a
 * negative. Turning it off only blocks new tentative votes; existing ones
 * are kept and stay visible.
 */
class Poll extends Model
{
    use PrismaDates;

    protected $table = 'polls';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'deadline',
        'title',
        'description',
        'location',
        'conferencing',
        'user_id',
        'recovery_email',
        'time_zone',
        'display_time_zone',
        'floating',
        'status',
        'closed_reason',
        'kind',
        'deleted',
        'deleted_at',
        'event_id',
        'scheduled_event_id',
        'hide_participants',
        'hide_scores',
        'results_visibility',
        'disable_comments',
        'require_participant_email',
        'allow_tentative_votes',
        'muted',
        'space_id',
    ];

    protected $attributes = [
        'floating' => false,
        'status' => 'open',
        'kind' => 'date',
        'deleted' => false,
        'hide_participants' => false,
        'hide_scores' => false,
        'results_visibility' => 'always',
        'disable_comments' => true,
        'require_participant_email' => false,
        'allow_tentative_votes' => true,
        'muted' => false,
    ];

    protected $casts = [
        'deadline' => 'datetime',
        'conferencing' => 'array',
        'floating' => 'boolean',
        'status' => PollStatus::class,
        'closed_reason' => PollClosedReason::class,
        'kind' => PollKind::class,
        'deleted' => 'boolean',
        'deleted_at' => 'datetime',
        'hide_participants' => 'boolean',
        'hide_scores' => 'boolean',
        'results_visibility' => ResultsVisibility::class,
        'disable_comments' => 'boolean',
        'require_participant_email' => 'boolean',
        'allow_tentative_votes' => 'boolean',
        'muted' => 'boolean',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function scheduledEvent(): BelongsTo
    {
        return $this->belongsTo(ScheduledEvent::class, 'scheduled_event_id');
    }

    public function space(): BelongsTo
    {
        return $this->belongsTo(Space::class, 'space_id');
    }

    public function options(): HasMany
    {
        return $this->hasMany(Option::class, 'poll_id');
    }

    public function participants(): HasMany
    {
        return $this->hasMany(Participant::class, 'poll_id');
    }

    public function comments(): HasMany
    {
        return $this->hasMany(Comment::class, 'poll_id');
    }

    public function votes(): HasMany
    {
        return $this->hasMany(Vote::class, 'poll_id');
    }

    public function invites(): HasMany
    {
        return $this->hasMany(PollInvite::class, 'poll_id');
    }

    public function activities(): HasMany
    {
        return $this->hasMany(PollActivity::class, 'poll_id');
    }
}