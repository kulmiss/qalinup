<?php

namespace App\Models;

use App\Models\Concerns\HasShareCode;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class StudySet extends Model
{
    use HasShareCode, SoftDeletes;

    protected $fillable = [
        'user_id',
        'title',
        'description',
        'visible_to',
        'editable_by',
    ];

    protected $casts = [
        'auto_hidden_at' => 'datetime',
        'created_at' => 'datetime',
        'updated_at' => 'datetime',
        'deleted_at' => 'datetime',
    ];

    /** Topics come with every set automatically. */
    protected $with = ['topics'];

    public function topics()
    {
        return $this->belongsToMany(\App\Models\Topic::class);
    }

    // Relationships
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function flashcards(): HasMany
    {
        return $this->hasMany(Flashcard::class)->orderBy('position');
    }

    /** Only content whose author isn't hidden (e.g. admins). */
    public function scopeFromVisibleAuthors($query)
    {
        return $query->whereHas('user', fn($q) => $q->visibleToPublic());
    }

    public function reports()
    {
        return $this->morphMany(\App\Models\Report::class, 'reportable');
    }
}
