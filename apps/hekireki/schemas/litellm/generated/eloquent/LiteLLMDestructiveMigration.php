<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class LiteLLMDestructiveMigration extends Model
{
    use PrismaDates;

    protected $table = 'LiteLLM_DestructiveMigration';

    protected $primaryKey = 'migration_name';

    protected $keyType = 'string';

    public $incrementing = false;

    public $timestamps = false;

    protected $fillable = [
        'migration_name',
        'applied_at',
    ];

    protected $casts = [
        'applied_at' => 'datetime',
    ];

    public function save(array $options = [])
    {
        if (! $this->exists) {
            if (! array_key_exists('applied_at', $this->attributes)) {
                $this->setAttribute('applied_at', $this->freshTimestamp());
            }
        }

        return parent::save($options);
    }
}