<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/**
 * A person outside the space that its members invite to polls. One row per
 * address per space: the address book belongs to the space, not to the
 * member who added the contact.
 *
 * @property string $source How the contact came to exist (`manual`, `import`, `invite`, `response`); validated by the feature schema, not a DB enum, so the vocabulary grows without migrations
 * @property string|null $created_by_id The member whose action created the contact. Attribution only, never a visibility scope; cleared when that member's account is deleted so the contact outlives them
 */
class Contact extends Model
{
    use PrismaDates;

    protected $table = 'contacts';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'space_id',
        'email',
        'name',
        'source',
        'created_by_id',
    ];

    public function space(): BelongsTo
    {
        return $this->belongsTo(Space::class, 'space_id');
    }

    public function createdBy(): BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by_id');
    }

    public function groups(): HasMany
    {
        return $this->hasMany(ContactGroupMember::class, 'contact_id');
    }
}