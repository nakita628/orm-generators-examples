<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;

class HaloAutomationRun extends \Illuminate\Database\Eloquent\Model
{
    use PrismaDates;

    const UPDATED_AT = null;

    protected $table = 'halo_automation_runs';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'automation_id',
        'occurrence_key',
        'scheduled_at',
        'manually_triggered_by_user_id',
        'instruction',
        'status',
        'reason',
        'agent_run_id',
        'agent_run_project_id',
    ];

    protected $casts = [
        'scheduled_at' => 'datetime',
    ];

    public function automation(): BelongsTo
    {
        return $this->belongsTo(HaloAutomation::class, 'automation_id');
    }

    public function manuallyTriggeredByUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'manually_triggered_by_user_id');
    }
}