<?php

namespace App\Models;

enum GatewayGuardrailTarget: string
{
    case LAST_TURN = 'LAST_TURN';
    case ENTIRE_INPUT = 'ENTIRE_INPUT';
    case OUTPUT = 'OUTPUT';
    case TOOL_CALL_ARGUMENTS = 'TOOL_CALL_ARGUMENTS';
    case TOOL_CALL_RESULTS = 'TOOL_CALL_RESULTS';
}