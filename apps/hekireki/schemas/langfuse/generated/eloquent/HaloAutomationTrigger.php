<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;

class HaloAutomationTrigger extends \Illuminate\Database\Eloquent\Model
{
    protected $table = 'halo_automation_triggers';

    protected $keyType = 'string';

    public $incrementing = false;

    public $timestamps = false;

    protected $fillable = [
        'id',
        'automation_id',
        'type',
        'position',
        'cron',
        'time_zone',
    ];

    protected $casts = [
        'type' => HaloAutomationTriggerType::class,
        'position' => 'integer',
    ];

    public function automation(): BelongsTo
    {
        return $this->belongsTo(HaloAutomation::class, 'automation_id');
    }
}