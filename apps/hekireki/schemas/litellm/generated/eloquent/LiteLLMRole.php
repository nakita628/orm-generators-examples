<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasVersion4Uuids;
use Illuminate\Database\Eloquent\Model;

class LiteLLMRole extends Model
{
    use HasVersion4Uuids;
    use PrismaDates;

    protected $table = 'LiteLLM_Role';

    protected $primaryKey = 'role_id';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'name',
        'description',
        'permissions',
        'version',
        'created_by',
        'updated_by',
    ];

    protected $attributes = [
        'description' => '',
        'version' => 1,
    ];

    protected $casts = [
        'permissions' => AsPrismaList::class,
        'version' => 'integer',
    ];
}