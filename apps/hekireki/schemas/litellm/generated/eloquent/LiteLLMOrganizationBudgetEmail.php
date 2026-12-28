<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class LiteLLMOrganizationBudgetEmail extends Model
{
    use PrismaDates;

    const KEY_COLUMNS = ['organization_id', 'period', 'percentage'];

    protected $table = 'LiteLLM_OrganizationBudgetEmail';

    protected $primaryKey = null;

    public $incrementing = false;

    public $timestamps = false;

    protected $fillable = [
        'organization_id',
        'period',
        'percentage',
        'budget_reset_at',
        'spend',
        'max_budget',
        'pending',
        'next_attempt_at',
        'attempt',
    ];

    protected $attributes = [
        'attempt' => 0,
    ];

    protected $casts = [
        'budget_reset_at' => 'datetime',
        'spend' => 'float',
        'max_budget' => 'float',
        'pending' => AsPrismaList::class,
        'next_attempt_at' => 'datetime',
        'attempt' => 'integer',
    ];

    public function save(array $options = [])
    {
        if (! $this->exists) {
            if (! array_key_exists('next_attempt_at', $this->attributes)) {
                $this->setAttribute('next_attempt_at', $this->freshTimestamp());
            }
        }

        return parent::save($options);
    }

    public function getKey()
    {
        $key = [];
        foreach (static::KEY_COLUMNS as $column) {
            $key[$column] = $this->getAttribute($column);
        }

        return $key;
    }

    public function newEloquentBuilder($query)
    {
        return new CompositeKeyBuilder($query);
    }

    public function newCollection(array $models = [])
    {
        return new CompositeKeyCollection($models);
    }

    public static function destroy($ids)
    {
        $count = 0;
        foreach ((new static())->newQuery()->whereKey(func_num_args() > 1 ? func_get_args() : $ids)->get() as $model) {
            if ($model->delete()) {
                $count++;
            }
        }

        return $count;
    }

    protected function setKeysForSaveQuery($query)
    {
        foreach (static::KEY_COLUMNS as $column) {
            $query->where($column, '=', $this->original[$column] ?? $this->getAttribute($column));
        }

        return $query;
    }

    protected function setKeysForSelectQuery($query)
    {
        foreach (static::KEY_COLUMNS as $column) {
            $query->where($column, '=', $this->original[$column] ?? $this->getAttribute($column));
        }

        return $query;
    }

    public function delete()
    {
        $this->mergeAttributesFromCachedCasts();

        if (! $this->exists) {
            return null;
        }

        if ($this->fireModelEvent('deleting') === false) {
            return false;
        }

        $this->touchOwners();
        $this->performDeleteOnModel();
        $this->fireModelEvent('deleted', false);

        return true;
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(LiteLLMOrganizationTable::class, 'organization_id');
    }
}