<?php

namespace App\Models;

enum AutomationRunStatus: string
{
    case QUEUED = 'QUEUED';
    case SENT = 'SENT';
    case SKIPPED = 'SKIPPED';
    case FAILED = 'FAILED';
}