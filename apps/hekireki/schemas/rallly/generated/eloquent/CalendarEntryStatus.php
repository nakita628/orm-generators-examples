<?php

namespace App\Models;

enum CalendarEntryStatus: string
{
    case pending = 'pending';
    case created = 'created';
    case failed = 'failed';
    case removing = 'removing';
    case removed = 'removed';
    case remove_failed = 'remove_failed';
}