<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasVersion4Uuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/**
 * @property string|null $sentByApiKeyId The API key that sent or scheduled the campaign; null when sent from the dashboard. No foreign
 * key: key rows are never deleted. Campaign emails carry no key of their own.
 */
class Campaign extends Model
{
    use HasVersion4Uuids;
    use PrismaDates;

    const CREATED_AT = 'createdAt';
    const UPDATED_AT = 'updatedAt';

    protected $table = 'campaigns';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'name',
        'description',
        'status',
        'subject',
        'body',
        'from',
        'fromName',
        'replyTo',
        'type',
        'tracking',
        'audienceType',
        'audienceCondition',
        'segmentId',
        'scheduledFor',
        'sentByApiKeyId',
        'totalRecipients',
        'sentCount',
        'deliveredCount',
        'openedCount',
        'clickedCount',
        'bouncedCount',
        'complainedCount',
        'unsubscribedCount',
        'untrackedCount',
        'archived',
        'projectId',
        'sentAt',
    ];

    protected $attributes = [
        'status' => 'DRAFT',
        'type' => 'MARKETING',
        'audienceType' => 'ALL',
        'totalRecipients' => 0,
        'sentCount' => 0,
        'deliveredCount' => 0,
        'openedCount' => 0,
        'clickedCount' => 0,
        'bouncedCount' => 0,
        'complainedCount' => 0,
        'unsubscribedCount' => 0,
        'untrackedCount' => 0,
        'archived' => false,
    ];

    protected $casts = [
        'status' => CampaignStatus::class,
        'type' => TemplateType::class,
        'tracking' => 'boolean',
        'audienceType' => CampaignAudienceType::class,
        'audienceCondition' => 'array',
        'scheduledFor' => 'datetime',
        'totalRecipients' => 'integer',
        'sentCount' => 'integer',
        'deliveredCount' => 'integer',
        'openedCount' => 'integer',
        'clickedCount' => 'integer',
        'bouncedCount' => 'integer',
        'complainedCount' => 'integer',
        'unsubscribedCount' => 'integer',
        'untrackedCount' => 'integer',
        'archived' => 'boolean',
        'sentAt' => 'datetime',
    ];

    public function segment(): BelongsTo
    {
        return $this->belongsTo(Segment::class, 'segmentId');
    }

    public function project(): BelongsTo
    {
        return $this->belongsTo(Project::class, 'projectId');
    }

    public function emails(): HasMany
    {
        return $this->hasMany(Email::class, 'campaignId');
    }
}