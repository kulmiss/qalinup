<?php

use App\Models\Topic;

$topic = Topic::where('slug', 'somali')
    ->withCount([
        'posts',
        'studySets',
        'posts as public_posts_count'     => fn ($q) => $q->where('visible_to', 'everyone'),
        'studySets as public_sets_count'  => fn ($q) => $q->where('visible_to', 'everyone'),
    ])
    ->first();

if (!$topic) {
    echo "No topic with slug 'somali'.\n";
    return;
}

echo "#{$topic->name} (active: " . ($topic->is_active ? 'yes' : 'no') . ")\n";
echo "Posts: {$topic->posts_count} (public: {$topic->public_posts_count})\n";
echo "Sets:  {$topic->study_sets_count} (public: {$topic->public_sets_count})\n";