<?php

namespace App\Models;

enum GatewayPolicyAssignmentScope: string
{
    case ORGANIZATION = 'ORGANIZATION';
    case GROUP = 'GROUP';
    case USER = 'USER';
    case API_KEY = 'API_KEY';
}