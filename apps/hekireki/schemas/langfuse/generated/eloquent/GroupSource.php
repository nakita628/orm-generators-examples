<?php

namespace App\Models;

enum GroupSource: string
{
    case SCIM = 'SCIM';
    case MANUAL = 'MANUAL';
}