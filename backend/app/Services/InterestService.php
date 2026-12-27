<?php

namespace App\Services;

use App\Models\Topic;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;

/**
 * What a user enjoys, from what they already do in the app.
 * Simple points, no machine learning:
 *
 *   Topic picked in onboarding ...... 3
 *   Saved a set in the topic ......... 2  (each)
 *   Searched / opened the topic ...... 2  (each, last 30 days)
 *   Made a set in the topic .......... 1.5
 *   Studied a set in the topic ....... 1  (each session, last 60 days)
 *   Made / liked a post in the topic . 1
 *
 * Each signal counts at most 10 times per topic, so one habit can't
 * drown out everything else. Cached for 5 minutes per user.
 */
class InterestService
{
    private const TTL = 300;

    /** Topic slug => points, best first (top 15). */
    public function topics(int $userId): array
    {
        return Cache::remember("interests:topics:$userId", self::TTL, fn() => $this->computeTopics($userId));
    }

    /** Author id => points, best first (top 20). People whose stuff you use. */
    public function authors(int $userId): array
    {
        return Cache::remember("interests:authors:$userId", self::TTL, fn() => $this->computeAuthors($userId));
    }

    /** Your top topics as full rows (id, name, slug), best first. */
    public function topTopics(int $userId, int $limit = 8): Collection
    {
        $slugs = array_slice(array_keys($this->topics($userId)), 0, $limit);
        if (!$slugs) {
            return collect();
        }

        $rows = Topic::active()->whereIn('slug', $slugs)->get(['id', 'name', 'slug'])->keyBy('slug');

        return collect($slugs)->map(fn($s) => $rows[$s] ?? null)->filter()->values();
    }

    /**
     * 0..1 match between an item's topics and yours (2 strong matches = 1).
     * $topics: Topic models (or anything with ->slug).
     */
    public function topicMatch(iterable $topics, array $mine): float
    {
        if (!$mine) {
            return 0;
        }
        $best = max($mine);
        $sum = 0;
        foreach ($topics as $t) {
            $sum += ($mine[$t->slug] ?? 0) / $best;
        }

        return min($sum / 2 + ($sum > 0 ? 0.25 : 0), 1);
    }

    /** 0..1 for how much you like this author. */
    public function authorMatch(int $authorId, array $authors): float
    {
        return $authors ? ($authors[$authorId] ?? 0) / max($authors) : 0;
    }

    /** Log a search or a topic visit. Never throws. */
    public static function logSearch(int $userId, ?string $query = null, ?int $topicId = null): void
    {
        rescue(fn() => DB::table('search_logs')->insert([
            'user_id'    => $userId,
            'query'      => $query !== null ? mb_substr(trim($query), 0, 100) : null,
            'topic_id'   => $topicId,
            'created_at' => now(),
        ]), null, false);
    }

    // ------------------------------------------------------------------

    private function computeTopics(int $u): array
    {
        $points = [];   // topic_id => points
        $add = function (iterable $counts, float $each) use (&$points) {
            foreach ($counts as $topicId => $n) {
                $points[$topicId] = ($points[$topicId] ?? 0) + $each * min((int) $n, 10);
            }
        };
        $count = fn($q) => $q->select('t.topic_id', DB::raw('count(*) as n'))
            ->groupBy('t.topic_id')
            ->pluck('n', 't.topic_id');

        // Picked in onboarding.
        $add(DB::table('user_topic')->where('user_id', $u)->pluck('topic_id')->countBy(), 3);

        // Studied (last 60 days).
        $add($count(DB::table('study_sessions as s')
            ->join('study_set_topic as t', 't.study_set_id', '=', 's.study_set_id')
            ->where('s.user_id', $u)
            ->where('s.created_at', '>=', now()->subDays(60))), 1);

        // Saved sets.
        $add($count(DB::table('study_set_bookmarks as b')
            ->join('study_set_topic as t', 't.study_set_id', '=', 'b.study_set_id')
            ->where('b.user_id', $u)), 2);

        // Own sets.
        $add($count(DB::table('study_sets as s')
            ->join('study_set_topic as t', 't.study_set_id', '=', 's.id')
            ->where('s.user_id', $u)
            ->whereNull('s.deleted_at')), 1.5);

        // Own posts.
        $add($count(DB::table('posts as p')
            ->join('post_topic as t', 't.post_id', '=', 'p.id')
            ->where('p.user_id', $u)
            ->whereNull('p.deleted_at')), 1);

        // Liked posts (last 60 days).
        $add($count(DB::table('post_likes as l')
            ->join('post_topic as t', 't.post_id', '=', 'l.post_id')
            ->where('l.user_id', $u)
            ->where('l.created_at', '>=', now()->subDays(60))), 1);

        // Searches and topic pages (last 30 days).
        $logs = rescue(fn() => DB::table('search_logs')
            ->where('user_id', $u)
            ->where('created_at', '>=', now()->subDays(30))
            ->latest('created_at')
            ->limit(100)
            ->get(['query', 'topic_id']), collect(), false);

        $add($logs->whereNotNull('topic_id')->pluck('topic_id')->countBy(), 2);

        // Typing "bio", "biol", "biology" is one search: keep only the
        // longest of a run of prefixes.
        $typed = $logs->pluck('query')
            ->filter(fn($q) => mb_strlen((string) $q) >= 3)
            ->map(fn($q) => mb_strtolower(trim($q)))
            ->values();
        $queries = $typed->reject(fn($q, $i) => $typed->contains(
            fn($other, $j) => $j !== $i && $other !== $q && str_starts_with($other, $q)
        ))->unique();
        if ($queries->isNotEmpty()) {
            // English and Somali names, so searches in either language count.
            $somali = Topic::translations('so');
            $all = Cache::remember('interests:all_topics', self::TTL, fn() => Topic::active()->get(['id', 'name', 'slug'])
                ->flatMap(fn($t) => array_filter([
                    [$t->id, mb_strtolower($t->getRawOriginal('name'))],
                    isset($somali[$t->slug]) ? [$t->id, mb_strtolower($somali[$t->slug])] : null,
                ]))
                ->values()
                ->all());

            $hits = [];
            foreach ($queries as $q) {
                foreach ($all as [$id, $name]) {
                    if (str_contains($q, $name) || str_contains($name, $q)) {
                        $hits[$id] = ($hits[$id] ?? 0) + 1;
                    }
                }
            }
            $add($hits, 2);
        }

        if (!$points) {
            return [];
        }

        $slugs = Topic::active()->whereIn('id', array_keys($points))->pluck('slug', 'id');

        $out = [];
        foreach ($points as $id => $p) {
            if (isset($slugs[$id])) {
                $out[$slugs[$id]] = round($p, 2);
            }
        }
        arsort($out);

        return array_slice($out, 0, 15, true);
    }

    private function computeAuthors(int $u): array
    {
        $points = [];
        $add = function (iterable $counts, float $each) use (&$points, $u) {
            foreach ($counts as $authorId => $n) {
                if ((int) $authorId === $u || !$authorId) {
                    continue;
                }
                $points[$authorId] = ($points[$authorId] ?? 0) + $each * min((int) $n, 10);
            }
        };

        // Sets you studied (last 60 days).
        $add(DB::table('study_sessions')
            ->where('user_id', $u)
            ->whereNotNull('set_owner_id')
            ->where('created_at', '>=', now()->subDays(60))
            ->select('set_owner_id', DB::raw('count(*) as n'))
            ->groupBy('set_owner_id')
            ->pluck('n', 'set_owner_id'), 1);

        // Posts you liked (last 60 days).
        $add(DB::table('post_likes as l')
            ->join('posts as p', 'p.id', '=', 'l.post_id')
            ->where('l.user_id', $u)
            ->where('l.created_at', '>=', now()->subDays(60))
            ->select('p.user_id', DB::raw('count(*) as n'))
            ->groupBy('p.user_id')
            ->pluck('n', 'p.user_id'), 1);

        // Sets you saved.
        $add(DB::table('study_set_bookmarks as b')
            ->join('study_sets as s', 's.id', '=', 'b.study_set_id')
            ->where('b.user_id', $u)
            ->select('s.user_id', DB::raw('count(*) as n'))
            ->groupBy('s.user_id')
            ->pluck('n', 's.user_id'), 2);

        arsort($points);

        return array_slice($points, 0, 20, true);
    }
}
