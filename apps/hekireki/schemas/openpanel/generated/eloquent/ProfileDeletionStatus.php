<?php

namespace App\Models;

enum ProfileDeletionStatus: string
{
    case pending = 'pending';
    case hidden = 'hidden';
    case done = 'done';
}