<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/**
 * What the OAuth server behind the hosted MCP endpoint stores: clients, grants, codes and tokens.
 * `id` is "<model>:<sha256 of the token or id>", so a copy of this table contains no usable token.
 */
class OauthRecord extends Model
{
    use PrismaDates;

    const CREATED_AT = 'createdAt';
    const UPDATED_AT = null;

    protected $table = 'oauth_records';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'model',
        'payload',
        'grantId',
        'expiresAt',
        'consumedAt',
    ];

    protected $casts = [
        'payload' => 'array',
        'expiresAt' => 'datetime',
        'consumedAt' => 'datetime',
    ];
}