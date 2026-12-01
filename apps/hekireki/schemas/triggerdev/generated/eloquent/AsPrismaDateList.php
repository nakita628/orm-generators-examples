<?php

namespace App\Models;

use Illuminate\Contracts\Database\Eloquent\CastsAttributes;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Date;

class AsPrismaDateList implements CastsAttributes
{
    public function __construct(private string $kind = 'timestamp')
    {
    }

    public function get(Model $model, string $key, mixed $value, array $attributes): ?array
    {
        if ($value === null) {
            return null;
        }
        $items = str_getcsv(substr((string) $value, 1, -1), ',', '"', '\\');

        return $items === [null] || $items === [''] ? [] : array_map(fn (string $item) => match ($this->kind) {
            'date' => Date::parse(substr($item, 0, 10), 'UTC'),
            'time' => Date::parse('1970-01-01 ' . preg_replace('/[+-]\d\d(:?\d\d)?$/', '', $item), 'UTC'),
            default => Date::parse($item, 'UTC'),
        }, $items);
    }

    public function set(Model $model, string $key, mixed $value, array $attributes): ?string
    {
        if ($value === null || is_string($value)) {
            return $value;
        }
        $format = match ($this->kind) {
            'date' => 'Y-m-d',
            'time' => 'H:i:s.vP',
            default => 'Y-m-d H:i:s.vP',
        };

        return '{' . implode(',', array_map(fn ($item) => '"' . Date::parse($item)->setTimezone('UTC')->format($format) . '"', $value)) . '}';
    }
}