<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasVersion4Uuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Automation extends Model
{
    use HasVersion4Uuids;
    use PrismaDates;

    const CREATED_AT = 'createdAt';
    const UPDATED_AT = 'updatedAt';

    protected $table = 'Automation';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'organizationId',
        'name',
        'platform',
        'data',
        'channels',
        'activated',
        'deletedAt',
    ];

    protected $attributes = [
        'activated' => true,
    ];

    protected $casts = [
        'channels' => AsPrismaList::class,
        'activated' => 'boolean',
        'deletedAt' => 'datetime',
    ];

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organizationId');
    }

    public function runs(): HasMany
    {
        return $this->hasMany(AutomationRun::class, 'automationId');
    }
}