<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/**
 * Durable ownership evidence for one in-flight v1 provisioning attempt.
 * A stale row is the only proof the reconciler accepts that the writer which
 * left a resource `pending` is gone; a `pending` resource without one has an
 * unknown owner and is never converged automatically.
 */
class ProvisionAttempt extends Model
{
    use PrismaDates;

    const ZONED_DATES = ['started_time', 'heartbeat_time'];
    const KEY_COLUMNS = ['resource_type', 'resource_id'];

    protected $table = 'provision_attempt';

    protected $primaryKey = null;

    public $incrementing = false;

    public $timestamps = false;

    protected $fillable = [
        'resource_type',
        'resource_id',
        'base_id',
        'attempt_id',
        'owner',
        'started_time',
        'heartbeat_time',
    ];

    protected $casts = [
        'started_time' => 'datetime',
        'heartbeat_time' => 'datetime',
    ];

    public function save(array $options = [])
    {
        if (! $this->exists) {
            if (! array_key_exists('started_time', $this->attributes)) {
                $this->setAttribute('started_time', $this->freshTimestamp());
            }
            if (! array_key_exists('heartbeat_time', $this->attributes)) {
                $this->setAttribute('heartbeat_time', $this->freshTimestamp());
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
}