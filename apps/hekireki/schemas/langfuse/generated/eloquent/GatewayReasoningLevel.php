<?php

namespace App\Models;

enum GatewayReasoningLevel: string
{
    case MINIMAL = 'MINIMAL';
    case LOW = 'LOW';
    case MEDIUM = 'MEDIUM';
    case HIGH = 'HIGH';
    case XHIGH = 'XHIGH';
    case MAX = 'MAX';
}