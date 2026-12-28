<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/**
 * @property int $version 1 sends the legacy payload with the raw secret header. 2 sends signed Standard Webhooks requests.
 * @property list<WebhookTriggerEvents> $eventTriggers Version 1 subscriptions.
 * @property list<string> $events Version 2 subscriptions, as dot-delimited event types such as `recipient.external_2fa_requested`.
 */
class Webhook extends Model
{
    use PrismaDates;

    const CREATED_AT = 'createdAt';
    const UPDATED_AT = 'updatedAt';

    protected $table = 'Webhook';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'webhookUrl',
        'version',
        'eventTriggers',
        'events',
        'secret',
        'enabled',
        'userId',
        'teamId',
    ];

    protected $attributes = [
        'version' => 1,
        'enabled' => true,
    ];

    protected $casts = [
        'version' => 'integer',
        'eventTriggers' => AsPrismaList::class . ':' . WebhookTriggerEvents::class,
        'events' => AsPrismaList::class,
        'enabled' => 'boolean',
        'userId' => 'integer',
        'teamId' => 'integer',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'userId');
    }

    public function team(): BelongsTo
    {
        return $this->belongsTo(Team::class, 'teamId');
    }

    public function webhookCalls(): HasMany
    {
        return $this->hasMany(WebhookCall::class, 'webhookId');
    }
}