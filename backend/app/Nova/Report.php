<?php

namespace App\Nova;

use Illuminate\Contracts\Database\Eloquent\Builder;
use Laravel\Nova\Fields\Badge;
use Laravel\Nova\Fields\BelongsTo;
use Laravel\Nova\Fields\DateTime;
use Laravel\Nova\Fields\ID;
use Laravel\Nova\Fields\Boolean;
use Laravel\Nova\Fields\MorphTo;
use Laravel\Nova\Fields\Select;
use Laravel\Nova\Fields\Textarea;
use Laravel\Nova\Http\Requests\NovaRequest;

class Report extends Resource
{
    public static $model = \App\Models\Report::class;

    public static $search = ['id', 'reason', 'details'];

    public static function label(): string
    {
        return 'Reports';
    }

    public static function indexQuery(NovaRequest $request, Builder $query): Builder
    {
        /** @var \Illuminate\Database\Eloquent\Builder $query */
        $query->with(['reporter', 'reportable']);

        // Pending first, newest first (unless the admin sorts a column).
        if (empty($request->query('orderBy'))) {
            $query->getQuery()->orders = [];
            $query->orderByRaw("status = 'pending' desc")->orderByDesc('created_at');
        }

        return $query;
    }

    public function fields(NovaRequest $request): array
    {
        return [
            ID::make()->sortable(),

            MorphTo::make('Reported item', 'reportable')
                ->types([Post::class, StudySet::class]),

            BelongsTo::make('Reporter', 'reporter', User::class)->searchable(),

            Select::make('Reason')->options([
                'spam'          => 'Spam',
                'inappropriate' => 'Inappropriate',
                'harassment'    => 'Harassment',
                'wrong_info'    => 'Wrong info',
                'copyright'     => 'Copyright',
                'other'         => 'Other',
            ])->displayUsingLabels()->filterable()->readonly(),

            Textarea::make('Details')->alwaysShow()->readonly(),

            Badge::make('Status')->map([
                'pending'   => 'warning',
                'dismissed' => 'info',
                'removed'   => 'danger',
            ])->filterable(),

            BelongsTo::make('Reviewed by', 'reviewer', User::class)->nullable()->onlyOnDetail(),
            DateTime::make('Reviewed at')->onlyOnDetail(),
            DateTime::make('Reported', 'created_at')->sortable()->exceptOnForms(),
            Boolean::make('Auto-hidden', function () {
                $item = $this->reportable;
                return $item && $item->trashed() && $item->auto_hidden_at !== null;
            }),

        ];
    }

    /**
     * Always visible and clickable; each action checks the report's
     * status itself and skips the ones it shouldn't touch.
     */
    public function actions(NovaRequest $request): array
    {
        return [
            (new Actions\RemoveReportedContent)->showInline(),
            (new Actions\DismissReport)->showInline(),
            (new Actions\RestoreReportedContent)->showInline(),
        ];
    }

    public function cards(NovaRequest $request): array
    {
        return [
            new Metrics\PendingReports,
            (new Metrics\ReportsByReason)->width('2/3'),
        ];
    }

    public function filters(NovaRequest $request): array
    {
        return [
            new Filters\CreatedFrom,
            new Filters\CreatedUntil,
        ];
    }
}
