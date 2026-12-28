<?php

namespace App\Models;

/** When participants can see how many votes each option has. */
enum ResultsVisibility: string
{
    case always = 'always';
    case afterResponse = 'afterResponse';
    case never = 'never';
}