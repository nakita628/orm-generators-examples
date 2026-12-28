<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class PendingFileDeletion extends Model
{
    use PrismaDates;

    protected $table = 'PendingFileDeletion';

    protected $keyType = 'string';

    public $incrementing = false;

    public $timestamps = false;

    protected $fillable = [
        'id',
        'workspaceId',
        'typebotId',
        'resultIds',
        'deleteBot',
        'exportVersion',
        'stores',
        'recheck',
        'nextAttemptAt',
    ];

    protected $attributes = [
        'recheck' => false,
    ];

    protected $casts = [
        'resultIds' => 'array',
        'deleteBot' => 'boolean',
        'stores' => 'array',
        'recheck' => 'boolean',
        'nextAttemptAt' => 'datetime',
    ];

    public function save(array $options = [])
    {
        if (! $this->exists) {
            if (! array_key_exists('nextAttemptAt', $this->attributes)) {
                $this->setAttribute('nextAttemptAt', $this->freshTimestamp());
            }
        }

        return parent::save($options);
    }
}