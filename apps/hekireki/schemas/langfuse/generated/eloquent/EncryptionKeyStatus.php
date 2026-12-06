<?php

namespace App\Models;

enum EncryptionKeyStatus: string
{
    case ACTIVE = 'ACTIVE';
    case DECRYPT_ONLY = 'DECRYPT_ONLY';
}