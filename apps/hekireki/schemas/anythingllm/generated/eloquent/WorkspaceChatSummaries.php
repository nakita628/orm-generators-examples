<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class WorkspaceChatSummaries extends Model
{
    use PrismaDates;

    const UPDATED_AT = null;

    protected $table = 'workspace_chat_summaries';

    protected $fillable = [
        'workspace_id',
        'thread_id',
        'user_id',
        'summary',
        'last_chat_id',
        'marker_chat_id',
        'chat_count',
        'original_tokens',
        'summary_tokens',
    ];

    protected $attributes = [
        'chat_count' => 0,
        'original_tokens' => 0,
        'summary_tokens' => 0,
    ];

    protected $casts = [
        'workspace_id' => 'integer',
        'thread_id' => 'integer',
        'user_id' => 'integer',
        'last_chat_id' => 'integer',
        'marker_chat_id' => 'integer',
        'chat_count' => 'integer',
        'original_tokens' => 'integer',
        'summary_tokens' => 'integer',
    ];

    public function workspace(): BelongsTo
    {
        return $this->belongsTo(Workspaces::class, 'workspace_id');
    }

    public function thread(): BelongsTo
    {
        return $this->belongsTo(WorkspaceThreads::class, 'thread_id');
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(Users::class, 'user_id');
    }
}