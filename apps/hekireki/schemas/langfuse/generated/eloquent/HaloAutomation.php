<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class HaloAutomation extends \Illuminate\Database\Eloquent\Model
{
    use PrismaDates;

    protected $table = 'halo_automations';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'project_id',
        'created_by_user_id',
        'name',
        'instruction',
        'schedule_cursor',
        'paused_at',
        'deleted_at',
    ];

    protected $casts = [
        'schedule_cursor' => 'datetime',
        'paused_at' => 'datetime',
        'deleted_at' => 'datetime',
    ];

    public function project(): BelongsTo
    {
        return $this->belongsTo(Project::class, 'project_id');
    }

    public function creator(): BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by_user_id');
    }

    public function triggers(): HasMany
    {
        return $this->hasMany(HaloAutomationTrigger::class, 'automation_id');
    }

    public function runs(): HasMany
    {
        return $this->hasMany(HaloAutomationRun::class, 'automation_id');
    }
}