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
            $q = trim((string) $request->query('q', ''));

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

                $topics = Topic::active()
                    ->where(fn($w) => $w->where('name', 'like', "%{$like}%")
                        ->when($slug !== '', fn($x) => $x->orWhere('slug', 'like', "{$slug}%")))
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

            return response()->json(['success' => true, 'data' => $topics]);
        } catch (\Throwable $e) {
            return $this->fail($request, 'TOPICS', $e, [], 'Failed to load topics');
        }
    }
}
