<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Topic;
use App\Support\ApiLogging;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class TopicController extends Controller
{
    use ApiLogging;

    /**
     * GET /api/v1/topics         → featured first, then most used (30)
     * GET /api/v1/topics?q=exam  → active topics matching the search (20)
     */
    public function index(Request $request)
    {
        try {
            // Same limit as the main search (100 characters).
            $q = $request->query('q', '');
            $q = is_string($q) ? mb_substr(trim($q), 0, 100) : '';

            // Only count posts people can actually see.
            $countVisible = [
                'posts as posts_count' => fn($p) => $p->where('visible_to', 'everyone'),
                'studySets as sets_count' => fn($s) => $s->where('visible_to', 'everyone'),
            ];

            if ($q === '') {
                $topics = Topic::active()
                    ->withCount($countVisible)
                    ->orderByDesc('is_featured')
                    ->orderByDesc('posts_count')
                    ->orderBy('name')
                    ->limit(30)
                    ->get();
            } else {
                $like = addcslashes($q, '%_\\');
                $slug = Str::slug($q);

                // Starter topics also match their Somali name ("bayo" → Biology).
                $translated = $slug === '' ? [] : array_keys(array_filter(
                    Topic::translations('so'),
                    fn($name) => str_contains(Str::slug($name), $slug),
                ));

                $topics = Topic::active()
                    ->where(fn($w) => $w->where('name', 'like', "%{$like}%")
                        ->when($slug !== '', fn($x) => $x->orWhere('slug', 'like', "{$slug}%"))
                        ->when($translated, fn($x) => $x->orWhereIn('slug', $translated)))
                    ->withCount($countVisible)
                    ->orderByDesc('posts_count')
                    ->orderBy('name')
                    ->limit(20)
                    ->get();
            }

            $this->debug($request, 'TOPICS', 'Topics served', [
                'query' => $q === '' ? null : 'search',
                'count' => $topics->count(),
            ]);

            return response()->json(['status' => true, 'data' => $topics]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'TOPICS', $e, [], 'Failed to load topics');
        }
    }
}
