<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Str;

class LiteLLMArtifactCommentTable extends Model
{
    use PrismaDates;

    const UPDATED_AT = null;
    const KEY_COLUMNS = ['artifact_id', 'comment_id'];

    protected $table = 'LiteLLM_ArtifactCommentTable';

    protected $primaryKey = null;

    public $incrementing = false;

    protected $fillable = [
        'artifact_id',
        'comment_id',
        'user_id',
        'parent_id',
        'body',
        'content_hash',
        'quote_start',
        'quote_end',
        'quote',
        'resolved',
    ];

    protected $attributes = [
        'resolved' => false,
    ];

    protected $casts = [
        'quote_start' => 'integer',
        'quote_end' => 'integer',
        'resolved' => 'boolean',
    ];

    public function save(array $options = [])
    {
        if (! $this->exists) {
            if (! array_key_exists('comment_id', $this->attributes)) {
                $this->setAttribute('comment_id', (string) Str::orderedUuid());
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

    public function artifact(): BelongsTo
    {
        return $this->belongsTo(LiteLLMArtifactTable::class, 'artifact_id');
    }

    public function author(): BelongsTo
    {
        return $this->belongsTo(LiteLLMUserTable::class, 'user_id');
    }
}