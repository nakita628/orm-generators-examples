<?php

namespace App\Models;

enum GatewayModelAccessAssignmentScope: string
{
    case ORGANIZATION = 'ORGANIZATION';
    case GROUP = 'GROUP';
    case USER = 'USER';
    case API_KEY = 'API_KEY';
}