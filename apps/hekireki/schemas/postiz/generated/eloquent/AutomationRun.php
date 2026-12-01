<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasVersion4Uuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class AutomationRun extends Model
{
    use HasVersion4Uuids;
    use PrismaDates;

    const CREATED_AT = 'createdAt';
    const UPDATED_AT = 'updatedAt';

    protected $table = 'AutomationRun';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'organizationId',
        'automationId',
        'integrationId',
        'platform',
        'accountId',
        'postId',
        'releaseId',
        'eventId',
        'senderId',
        'senderName',
        'text',
        'status',
        'reason',
        'replyId',
        'messageId',
        'recipientId',
    ];

    protected $attributes = [
        'status' => 'QUEUED',
    ];

    protected $casts = [
        'status' => AutomationRunStatus::class,
    ];

    public function automation(): BelongsTo
    {
        return $this->belongsTo(Automation::class, 'automationId');
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organizationId');
    }
}