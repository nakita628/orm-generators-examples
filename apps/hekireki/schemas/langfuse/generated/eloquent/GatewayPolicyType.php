<?php

namespace App\Models;

enum GatewayPolicyType: string
{
    case MODEL_ACCESS = 'MODEL_ACCESS';
    case MODEL_RATE_LIMIT = 'MODEL_RATE_LIMIT';
    case MCP_ACCESS = 'MCP_ACCESS';
}