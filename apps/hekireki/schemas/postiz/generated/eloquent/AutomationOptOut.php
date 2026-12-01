<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasVersion4Uuids;
use Illuminate\Database\Eloquent\Model;

class AutomationOptOut extends Model
{
    use HasVersion4Uuids;
    use PrismaDates;

    const CREATED_AT = 'createdAt';
    const UPDATED_AT = null;

    protected $table = 'AutomationOptOut';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'platform',
        'accountId',
        'senderId',
    ];
}