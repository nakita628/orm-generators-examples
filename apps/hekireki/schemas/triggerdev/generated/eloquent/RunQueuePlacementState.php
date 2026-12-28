<?php

namespace App\Models;

enum RunQueuePlacementState: string
{
    case PLACING = 'PLACING';
    case STABLE = 'STABLE';
    case MOVING = 'MOVING';
    case RETIRED = 'RETIRED';
}