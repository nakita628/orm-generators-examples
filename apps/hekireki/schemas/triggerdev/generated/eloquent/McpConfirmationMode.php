<?php

namespace App\Models;

enum McpConfirmationMode: string
{
    case ASK = 'ASK';
    case SKIP = 'SKIP';
}