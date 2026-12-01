<?php

namespace App\Models;

enum McpClientBlockScope: string
{
    case CONNECTION = 'CONNECTION';
    case ORGANIZATION_CLIENT = 'ORGANIZATION_CLIENT';
}