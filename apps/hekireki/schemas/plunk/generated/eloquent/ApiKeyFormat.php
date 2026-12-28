<?php

namespace App\Models;

enum ApiKeyFormat: string
{
    case LEGACY = 'LEGACY';
    case V1 = 'V1';
}