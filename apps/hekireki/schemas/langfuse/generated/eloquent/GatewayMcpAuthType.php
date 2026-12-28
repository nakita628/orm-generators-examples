<?php

namespace App\Models;

enum GatewayMcpAuthType: string
{
    case NONE = 'NONE';
    case API_KEY_SHARED = 'API_KEY_SHARED';
    case API_KEY_USER = 'API_KEY_USER';
    case OAUTH_USER = 'OAUTH_USER';
    case OAUTH_CLIENT_CREDENTIALS = 'OAUTH_CLIENT_CREDENTIALS';
}