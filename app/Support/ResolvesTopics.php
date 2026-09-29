<?php

namespace App\Support;

use App\Models\Topic;
use Illuminate\Support\Str;

/**
 * Topic rules shared by posts and study sets.
 * Needs ResolvesAppConfig (for configInt) on the same class.
 */
trait ResolvesTopics
{
    protected function maxTopics(): int
    {
        return max(1, $this->configInt('post_max_topics', 3));
    }

    protected function topicLength(): int
    {
        return max(2, $this->configInt('topic_max_length', 30));
    }

    /** [rules, messages] for a `topics[]` array of names. */
    protected function topicRules(): array
    {
        $max = $this->maxTopics();
        $len = $this->topicLength();

        return [
            [
                'topics'   => "nullable|array|max:{$max}",
                'topics.*' => ['string', 'min:2', "max:{$len}", 'regex:/^[\pL\pN ]+$/u'],
            ],
            [
                'topics.max'     => "You can add up to {$max} topics.",
                'topics.*.regex' => 'Topics can only use letters, numbers and spaces.',
                'topics.*.min'   => 'Topics need at least 2 characters.',
                'topics.*.max'   => "Topics can be at most {$len} characters.",
            ],
        ];
    }

    /**
     * Turns topic names into ids, creating new topics as needed.
     * Returns an error message instead if a name is blocked.
     */
    protected function resolveTopics(array $names, int $userId): array|string
    {
        $ids = [];

        foreach ($names as $raw) {
            $name = preg_replace('/\s+/u', ' ', trim((string) $raw));
            $slug = Str::slug($name);
            if ($slug === '') {
                continue;
            }

            $topic = Topic::where('slug', $slug)->first();

            if ($topic && !$topic->is_active) {
                return "#{$name} isn't allowed.";
            }

            $topic ??= Topic::firstOrCreate(
                ['slug' => $slug],
                ['name' => $name, 'created_by' => $userId, 'is_active' => true],
            );

            $ids[] = $topic->id;
        }

        return array_values(array_unique($ids));
    }
}