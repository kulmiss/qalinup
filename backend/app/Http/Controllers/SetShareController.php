<?php

namespace App\Http\Controllers;

use App\Models\Config;
use App\Models\StudySet;
use App\Support\ShareCards;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Str;

class SetShareController extends Controller
{
    /**
     * Public page for a shared flashcard set, with a preview picture.
     * GET /s/{code}            -> set
     * GET /s/{code}?play=match -> Match challenge (also speed)
     *
     * {code} is the set's random share code. Old links with the numeric
     * id still work, but only for public sets.
     */
    public function show(Request $request, string $key)
    {
        // Never "only me", deleted, or from hidden (admin) authors.
        $set = StudySet::with('user:id,name,photo')
            ->withCount('flashcards')
            ->sharedByKey($key)
            ->fromVisibleAuthors()
            ->first();

        if (!$set) {
            abort(404);
        }

        Log::info('[SET_SHARE] Shared set opened', ['set_id' => $set->id, 'ip' => $request->ip()]);

        $brand = Config::appName();
        $name  = $set->user?->name ?? 'Someone';
        $count = (int) $set->flashcards_count;
        $desc  = trim((string) $set->description);

        // A challenge link keeps its game when opened in the app.
        $play  = in_array($request->query('play'), ['match', 'speed'], true) ? $request->query('play') : null;
        $title = $play
            ? ($play === 'match' ? "Beat my Match time: {$set->title}" : "Beat my Speed Round score: {$set->title}")
            : "{$set->title} · {$count} " . ($count === 1 ? 'card' : 'cards');

        return view('share.set', [
            'set'         => $set,
            'name'        => $name,
            'count'       => $count,
            'preview'     => $set->flashcards()->orderBy('position')->limit(3)->get(['term', 'definition']),
            'brand'       => $brand,
            'title'       => $title,
            'description' => $desc !== ''
                ? Str::limit($desc, 160)
                : "Study {$count} flashcards by {$name} on {$brand}",
            'url'         => url("/s/{$set->share_code}"),
            'path'        => "s/{$set->share_code}" . ($play ? "?play={$play}" : ''),
            'image'       => ShareCards::url('set', $set->share_code, ShareCards::set($set)),
            'imageAlt'    => "{$set->title} flashcards",
            'ogType'      => 'article',
            'openLabel'   => $play ? 'Take the challenge' : 'Study in the app',
            'package'     => config('app.android_package'),
            'storeUrl'    => config('app.play_store_url'),
        ]);
    }
}
