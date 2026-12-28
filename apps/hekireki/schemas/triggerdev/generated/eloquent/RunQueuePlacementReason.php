<?php

namespace App\Models;

enum RunQueuePlacementReason: string
{
    case ENV_PIN = 'ENV_PIN';
    case ORG_PIN = 'ORG_PIN';
    case REBALANCE = 'REBALANCE';
    case DEFAULT_RULE = 'DEFAULT_RULE';
}