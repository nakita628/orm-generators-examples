<?php

namespace App\Models;

enum ReportVisibility: string
{
    case PRIVATE = 'PRIVATE';
    case PROJECT = 'PROJECT';
}