<?php

namespace App\Http\Controllers;

use App\Models\StudySet;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Str;

class SetShareController extends Controller
{
    /** GET /s/{id} — public page for a shared flashcard set. */
    public function show(Request $request, $id)
    {
        $set = StudySet::with('user:id,name,photo')
            ->withCount('flashcards')
            ->where('visible_to', '!=', 'just_me')
            ->find($id);

        if (!$set) {
            abort(404);
        }

        Log::info('[SET_SHARE] Shared set opened', [
            'set_id' => $set->id,
            'ip'     => $request->ip(),
        ]);

        $name  = $set->user?->name ?? 'Someone';
        $count = $set->flashcards_count;
        $desc  = trim((string) $set->description);

        return view('share.set', [
            'set'         => $set,
            'name'        => $name,
            'count'       => $count,
            'preview'     => $set->flashcards()->orderBy('position')->limit(3)->get(['term', 'definition']),
            'title'       => "{$set->title} · {$count} cards",
            'description' => $desc !== ''
                ? Str::limit($desc, 160)
                : "Study {$count} flashcards by {$name} on Ilays",
            'url'         => url("/s/{$set->id}"),
            'path'        => "s/{$set->id}",
            'storeUrl'    => config('app.play_store_url'),
        ]);
    }
}