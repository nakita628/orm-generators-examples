<?php

namespace App\Models;

enum BlobStorageIntegrationScope: string
{
    case PROJECT = 'PROJECT';
    case ORGANIZATION = 'ORGANIZATION';
}