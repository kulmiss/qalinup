<?php

namespace App\Http\Controllers\Api;

use App\Models\Collection;
use App\Http\Controllers\Controller;
use App\Models\Question;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class CollectionController extends Controller
{
    /**
     * GET /api/collections
     * Returns a list of all collections (decks) with their question counts.
     */
    public function index(Request $request)
    {
        $collections = Collection::withCount('questions')->latest()->get();

        return response()->json([
            'success' => true,
            'data' => $collections
        ]);
    }

    /**
     * POST /api/collections
     * Receives a new collection and its flashcards from Flutter and saves them.
     */
    public function store(Request $request)
    {
        $validated = $request->validate([
            'user_id' => 'required|exists:users,id',
            'title' => 'required|string|max:255',
            'description' => 'nullable|string',
            'questions' => 'required|array|min:1',
            'questions.*.question_text' => 'required|string',
            'questions.*.answer_text' => 'required|string',
        ]);

        return DB::transaction(function () use ($validated) {
            $collection = Collection::create([
                'user_id' => $validated['user_id'],
                'title' => $validated['title'],
                'description' => $validated['description'] ?? null,
            ]);

            $collection->questions()->createMany($validated['questions']);

            return response()->json([
                'success' => true,
                'message' => 'Collection created successfully!',
                'data' => $collection->load('questions')
            ], 201);
        });
    }

    /**
     * GET /api/collections/{id}
     * Returns a single collection with all its flashcards for study mode.
     */
    public function show($id)
    {
        $collection = Collection::with('questions')->findOrFail($id);

        return response()->json([
            'success' => true,
            'data' => $collection
        ]);
    }

    /**
     * GET /api/questions/{id}/quiz
     * Dynamically generates multiple-choice options for a question using 
     * other answers from the same collection (Quizlet style).
     */
    public function getQuizQuestion($id)
    {
        $currentQuestion = Question::findOrFail($id);
        $collectionId = $currentQuestion->collection_id;

        // Grab other answers from the same collection to use as wrong options
        $otherAnswers = Question::where('collection_id', $collectionId)
            ->where('id', '!=', $currentQuestion->id)
            ->pluck('answer_text')
            ->toArray();

        // Handle collections with very few cards gracefully (e.g., 2 cards total)
        $numberOfDistractors = min(3, count($otherAnswers));
        
        $wrongOptions = [];
        if ($numberOfDistractors > 0) {
            $wrongOptions = collect($otherAnswers)
                ->random($numberOfDistractors)
                ->toArray();
        }

        // Combine correct answer with wrong choices and shuffle them
        $allOptions = array_merge([$currentQuestion->answer_text], $wrongOptions);
        shuffle($allOptions);

        return response()->json([
            'success' => true,
            'data' => [
                'id' => $currentQuestion->id,
                'question_text' => $currentQuestion->question_text,
                'correct_answer' => $currentQuestion->answer_text,
                'options' => $allOptions, // Ready for your Flutter UI radio/choice buttons
            ]
        ]);
    }
}