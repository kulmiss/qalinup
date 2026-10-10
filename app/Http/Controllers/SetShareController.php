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
     * GET /s/{id}            -> set
     * GET /s/{id}?play=match -> Match challenge (also speed)
     */
    public function show(Request $request, $id)
    {
        // Public and "anyone with link" sets only; never "only me",
        // deleted, or from hidden (admin) authors.
        $set = StudySet::with('user:id,name,photo')
            ->withCount('flashcards')
            ->where('visible_to', '!=', 'just_me')
            ->fromVisibleAuthors()
            ->find($id);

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
            'url'         => url("/s/{$set->id}"),
            'path'        => "s/{$set->id}" . ($play ? "?play={$play}" : ''),
            'image'       => ShareCards::url('set', $set->id, ShareCards::set($set)),
            'imageAlt'    => "{$set->title} flashcards",
            'ogType'      => 'article',
            'openLabel'   => $play ? 'Take the challenge' : 'Study in the app',
            'package'     => config('app.android_package'),
            'storeUrl'    => config('app.play_store_url'),
        ]);
    }
}
