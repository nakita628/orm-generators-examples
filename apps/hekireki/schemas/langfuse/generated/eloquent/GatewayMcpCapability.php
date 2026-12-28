<?php

namespace App\Models;

enum GatewayMcpCapability: string
{
    case TOOLS = 'TOOLS';
    case PROMPTS = 'PROMPTS';
    case RESOURCES = 'RESOURCES';
}