<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * @property string|null $apiKeyId Secret key that made the request. No foreign key: key rows are never deleted. Its index
 * (apiKeyId, createdAt DESC) is built by the background index builder.
 * @property string|null $mcpConnectionId AI app connection that made the request. No foreign key, like apiKeyId.
 */
class ApiRequest extends Model
{
    use PrismaDates;

    const CREATED_AT = 'createdAt';
    const UPDATED_AT = null;

    protected $table = 'api_requests';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'method',
        'path',
        'statusCode',
        'duration',
        'projectId',
        'userId',
        'authType',
        'apiKeyId',
        'mcpConnectionId',
        'ip',
        'userAgent',
        'errorCode',
        'errorMessage',
        'requestSize',
        'responseSize',
    ];

    protected $casts = [
        'statusCode' => 'integer',
        'duration' => 'integer',
        'requestSize' => 'integer',
        'responseSize' => 'integer',
    ];

    public function project(): BelongsTo
    {
        return $this->belongsTo(Project::class, 'projectId');
    }
}