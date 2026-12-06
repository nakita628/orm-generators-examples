<?php

namespace App\Models;


class EncryptionKey extends \Illuminate\Database\Eloquent\Model
{
    use PrismaDates;

    protected $table = 'encryption_keys';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'version',
        'wrapped_key',
        'provider',
        'kek_ref',
        'status',
    ];

    protected $attributes = [
        'status' => 'ACTIVE',
    ];

    protected $casts = [
        'version' => 'integer',
        'wrapped_key' => AsBytes::class,
        'status' => EncryptionKeyStatus::class,
    ];
}