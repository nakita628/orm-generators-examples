<?php

namespace App\Models;

enum GatewayMcpServerType: string
{
    case REMOTE = 'REMOTE';
    case VIRTUAL = 'VIRTUAL';
}