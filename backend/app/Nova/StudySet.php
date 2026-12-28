<?php

namespace App\Nova;

use App\Nova\Filters\ModerationStatus;
use Illuminate\Contracts\Database\Eloquent\Builder;
use Laravel\Nova\Fields\Badge;
use Laravel\Nova\Fields\BelongsTo;
use Laravel\Nova\Fields\DateTime;
use Laravel\Nova\Fields\HasMany;
use Laravel\Nova\Fields\ID;
use Laravel\Nova\Fields\MorphMany;
use Laravel\Nova\Fields\Number;
use Laravel\Nova\Fields\Select;
use Laravel\Nova\Fields\Text;
use Laravel\Nova\Fields\BelongsToMany;
use Laravel\Nova\Fields\Textarea;
use Laravel\Nova\Http\Requests\NovaRequest;

class StudySet extends Resource
{
    public static $model = \App\Models\StudySet::class;

    public static $title = 'title';

    public static $search = [
        'id',
        'title',
        'description',
    ];

    /**
     * Admins see everything, including auto-hidden / removed (trashed)
     * items — the Moderation badge shows which is which.
     */
    public static function indexQuery(NovaRequest $request, Builder $query): Builder
    {
        /** @var \Illuminate\Database\Eloquent\Builder $query */
        return $query
            ->withTrashed()
            ->with('user')
            ->withCount([
                'flashcards',
                'reports as pending_reports_count' => fn($q) => $q->where('status', 'pending'),
            ]);
    }

    public static function detailQuery(NovaRequest $request, Builder $query): Builder
    {
        /** @var \Illuminate\Database\Eloquent\Builder $query */
        $query = parent::detailQuery($request, $query);

        return $query->withCount([
            'reports as pending_reports_count' => fn($q) => $q->where('status', 'pending'),
        ]);
    }

    public function fields(NovaRequest $request): array
    {
        return [
            ID::make()->sortable(),

            BelongsTo::make('User')
                ->sortable()
                ->searchable(),

            Text::make('Title')
                ->sortable()
                ->rules('required', 'max:255'),

            Textarea::make('Description')
                ->nullable()
                ->hideFromIndex(),

            Select::make('Visible To')
                ->options([
                    'everyone'         => 'Everyone',
                    'just_me'          => 'Just me',
                    'people_with_link' => 'People with link',
                ])
                ->displayUsingLabels()
                ->sortable()
                ->rules('required'),

            Select::make('Editable By')
                ->options([
                    'just_me'                => 'Just me',
                    'everyone'               => 'Anyone who can see it',
                    'people_with_permission' => 'People with permission',
                ])
                ->displayUsingLabels()
                ->sortable()
                ->rules('required'),

            Number::make('Cards', 'flashcards_count')
                ->onlyOnIndex()
                ->sortable(),

            // ---- Moderation ----
            Badge::make('Moderation', fn() => $this->moderationStatus())
                ->map([
                    'Active'      => 'success',
                    'Reported'    => 'warning',
                    'Auto-hidden' => 'danger',
                    'Removed'     => 'danger',
                ])
                ->exceptOnForms(),

            Number::make('Pending reports', fn() => $this->pendingReports())
                ->exceptOnForms(),

            DateTime::make('Auto-hidden at', 'auto_hidden_at')
                ->onlyOnDetail(),

            HasMany::make('Flashcards'),

            MorphMany::make('Reports', 'reports', Report::class),

            DateTime::make('Created At')
                ->sortable()
                ->exceptOnForms(),

            DateTime::make('Updated At')
                ->sortable()
                ->exceptOnForms(),

            BelongsToMany::make('Topics', 'topics', Topic::class),
        ];
    }

    /**
     * Active      – visible, no pending reports
     * Reported    – visible, but has pending reports
     * Auto-hidden – hidden by reports, waiting for a moderator
     * Removed     – hidden by a moderator (or deleted by its owner)
     */
    protected function moderationStatus(): string
    {
        /** @var \App\Models\StudySet $set */
        $set = $this->resource;

        if ($set->trashed()) {
            return $set->auto_hidden_at ? 'Auto-hidden' : 'Removed';
        }

        return $this->pendingReports() > 0 ? 'Reported' : 'Active';
    }

    protected function pendingReports(): int
    {
        /** @var \App\Models\StudySet $set */
        $set = $this->resource;

        // Loaded by index/detail query; falls back to a query elsewhere.
        return (int) ($set->pending_reports_count
            ?? $set->reports()->where('status', 'pending')->count());
    }


    public function lenses(NovaRequest $request): array
    {
        return [];
    }

    public function actions(NovaRequest $request): array
    {
        return [];
    }

    public function cards(NovaRequest $request): array
    {
        return [
            new Metrics\NewStudySets,
            new Metrics\NewFlashcards,
            new Metrics\TopTopics,
            (new Metrics\StudySetsPerDay)->width('full'),
        ];
    }

    public function filters(NovaRequest $request): array
    {
        return [
            new ModerationStatus,
            new Filters\PostVisibility,
            new Filters\TopicFilter,
            new Filters\CreatedFrom,
            new Filters\CreatedUntil,
        ];
    }
}
