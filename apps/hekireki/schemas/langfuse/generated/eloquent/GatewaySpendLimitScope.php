<?php

namespace App\Models;

enum GatewaySpendLimitScope: string
{
    case API_KEY = 'API_KEY';
    case USER = 'USER';
    case GROUP = 'GROUP';
    case GROUP_MEMBER_DEFAULT = 'GROUP_MEMBER_DEFAULT';
    case API_KEY_DEFAULT = 'API_KEY_DEFAULT';
    case USER_DEFAULT = 'USER_DEFAULT';
    case ORGANIZATION = 'ORGANIZATION';
}