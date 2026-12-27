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
                'topics.max'     => __('You can add up to :count topics.', ['count' => $max]),
                'topics.*.regex' => __('Topics can only use letters, numbers and spaces.'),
                'topics.*.min'   => __('Topics need at least 2 characters.'),
                'topics.*.max'   => __('Topics can be at most :count characters.', ['count' => $len]),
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
            // A Somali starter name ("Bayoloji") joins the English topic.
            $slug = Topic::slugForTranslatedName($name) ?? Str::slug($name);
            if ($slug === '') {
                continue;
            }

            $topic = Topic::where('slug', $slug)->first();

            if ($topic && !$topic->is_active) {
                return __('#:name isn\'t allowed.', ['name' => $name]);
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