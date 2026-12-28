<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class ProfileDeletion extends Model
{
    use PrismaDates;

    const CREATED_AT = 'createdAt';
    const UPDATED_AT = 'updatedAt';

    protected $table = 'profile_deletions';

    protected $keyType = 'string';

    protected $fillable = [
        'id',
        'projectId',
        'profileId',
        'status',
        'requestedAt',
        'sessionIds',
        'attempts',
        'nextAttemptAt',
        'hiddenAt',
        'completedAt',
    ];

    protected $attributes = [
        'status' => 'pending',
        'attempts' => 0,
    ];

    protected $casts = [
        'status' => ProfileDeletionStatus::class,
        'requestedAt' => 'datetime',
        'sessionIds' => AsPrismaList::class,
        'attempts' => 'integer',
        'nextAttemptAt' => 'datetime',
        'hiddenAt' => 'datetime',
        'completedAt' => 'datetime',
    ];

    public function save(array $options = [])
    {
        if (! $this->exists) {
            if (! array_key_exists('requestedAt', $this->attributes)) {
                $this->setAttribute('requestedAt', $this->freshTimestamp());
            }
        }

        return parent::save($options);
    }

    public function project(): BelongsTo
    {
        return $this->belongsTo(Project::class, 'projectId');
    }
}