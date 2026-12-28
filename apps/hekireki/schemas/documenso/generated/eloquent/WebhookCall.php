<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * @property WebhookTriggerEvents|null $event Version 1 calls only.
 * @property string|null $eventType Version 2 calls only, such as `recipient.external_2fa_requested`.
 * @property string|null $eventId Version 2 calls only. The `id` of the event, sent in the `webhook-id` header.
 */
class WebhookCall extends Model
{
    use PrismaDates;

    const CREATED_AT = 'createdAt';
    const UPDATED_AT = null;

    protected $table = 'WebhookCall';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'status',
        'url',
        'event',
        'eventType',
        'eventId',
        'requestBody',
        'responseCode',
        'responseHeaders',
        'responseBody',
        'webhookId',
    ];

    protected $casts = [
        'status' => WebhookCallStatus::class,
        'event' => WebhookTriggerEvents::class,
        'requestBody' => 'array',
        'responseCode' => 'integer',
        'responseHeaders' => 'array',
        'responseBody' => 'array',
    ];

    public function webhook(): BelongsTo
    {
        return $this->belongsTo(Webhook::class, 'webhookId');
    }
}