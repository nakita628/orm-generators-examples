<?php

namespace App\Models;

enum MfaFactorType: string
{
    case TOTP = 'TOTP';
    case PASSKEY = 'PASSKEY';
}