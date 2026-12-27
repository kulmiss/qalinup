<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** One question sent to the AI. Only successful ones count for the limit. */
class AiRequest extends Model
{
    public const UPDATED_AT = null; // only created_at

    public const SUCCESS = 'success';
    public const EMPTY   = 'empty';  // the AI answered, but found no cards
    public const FAILED  = 'failed'; // the AI was down, or its answer was broken

    protected $fillable = ['user_id', 'kind', 'pages', 'status', 'input_tokens', 'output_tokens'];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
