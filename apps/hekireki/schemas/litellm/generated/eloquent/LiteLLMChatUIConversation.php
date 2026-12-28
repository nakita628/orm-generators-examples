<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class LiteLLMChatUIConversation extends Model
{
    use PrismaDates;

    protected $table = 'LiteLLM_ChatUIConversation';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'owner',
        'title',
        'default_model',
        'a2a_agent_id',
        'pinned',
        'archived',
        'revision',
        'a2a_context_id',
        'a2a_task_id',
        'active',
    ];

    protected $attributes = [
        'pinned' => false,
        'archived' => false,
        'revision' => 0,
    ];

    protected $casts = [
        'pinned' => 'boolean',
        'archived' => 'boolean',
        'revision' => 'integer',
        'active' => 'array',
    ];

    public function messages(): HasMany
    {
        return $this->hasMany(LiteLLMChatUIMessage::class, 'conversation_id');
    }
}