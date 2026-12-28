<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Report extends \Illuminate\Database\Eloquent\Model
{
    use PrismaDates;

    protected $table = 'reports';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'project_id',
        'owner_id',
        'visibility',
        'title',
    ];

    protected $attributes = [
        'visibility' => 'PRIVATE',
    ];

    protected $casts = [
        'visibility' => ReportVisibility::class,
    ];

    public function project(): BelongsTo
    {
        return $this->belongsTo(Project::class, 'project_id');
    }

    public function owner(): BelongsTo
    {
        return $this->belongsTo(User::class, 'owner_id');
    }

    public function versions(): HasMany
    {
        return $this->hasMany(ReportVersion::class, 'report_id');
    }
}