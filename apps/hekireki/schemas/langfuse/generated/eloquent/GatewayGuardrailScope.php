<?php

namespace App\Models;

enum GatewayGuardrailScope: string
{
    case LAST_TURN = 'LAST_TURN';
    case ENTIRE_INPUT = 'ENTIRE_INPUT';
    case OUTPUT = 'OUTPUT';
    case LAST_TURN_AND_OUTPUT = 'LAST_TURN_AND_OUTPUT';
    case ENTIRE_INPUT_AND_OUTPUT = 'ENTIRE_INPUT_AND_OUTPUT';
}