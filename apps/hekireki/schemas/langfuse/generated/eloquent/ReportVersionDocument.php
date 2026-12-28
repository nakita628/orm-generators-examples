<?php

namespace App\Models;


/**
 * @property bool $deleted Tombstone: if this is the latest row at or before the requested revision,
 * omit the document rather than falling back to an older row.
 */
class ReportVersionDocument extends \Illuminate\Database\Eloquent\Model
{
    const KEY_COLUMNS = ['report_id', 'report_version', 'document_id'];

    protected $table = 'report_version_documents';

    protected $primaryKey = null;

    public $incrementing = false;

    public $timestamps = false;

    protected $fillable = [
        'report_id',
        'document_id',
        'report_version',
        'title',
        'properties',
        'blocks',
        'deleted',
    ];

    protected $attributes = [
        'properties' => '{}',
        'deleted' => false,
    ];

    protected $casts = [
        'report_version' => 'integer',
        'properties' => 'array',
        'blocks' => 'array',
        'deleted' => 'boolean',
    ];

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