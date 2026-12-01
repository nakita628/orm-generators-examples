<?php

namespace App\Models;

enum GatewayGuardrailType: string
{
    case REGEX = 'REGEX';
    case BEDROCK = 'BEDROCK';
    case OPENAI_MODERATION = 'OPENAI_MODERATION';
    case LAKERA = 'LAKERA';
    case DECISION_MODEL = 'DECISION_MODEL';
}