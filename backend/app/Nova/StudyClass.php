<?php

namespace App\Nova;

use Illuminate\Contracts\Database\Eloquent\Builder;
use Illuminate\Http\Request;
use Laravel\Nova\Fields\BelongsTo;
use Laravel\Nova\Fields\BelongsToMany;
use Laravel\Nova\Fields\DateTime;
use Laravel\Nova\Fields\ID;
use Laravel\Nova\Fields\Number;
use Laravel\Nova\Fields\Text;
use Laravel\Nova\Http\Requests\NovaRequest;

/** Look at classes and delete bad ones. Teachers change them in the app. */
class StudyClass extends Resource
{
    public static $model = \App\Models\StudyClass::class;

    public static $title = 'name';

    public static $search = ['id', 'name', 'join_code'];

    public static function label(): string
    {
        return 'Classes';
    }

    public static function singularLabel(): string
    {
        return 'Class';
    }

    public static function uriKey(): string
    {
        return 'classes';
    }

    public static function indexQuery(NovaRequest $request, Builder $query): Builder
    {
        return $query->with('owner')->withCount(['members', 'sets']);
    }

    public static function detailQuery(NovaRequest $request, Builder $query): Builder
    {
        return parent::detailQuery($request, $query)->withCount(['members', 'sets']);
    }

    public function fields(NovaRequest $request): array
    {
        return [
            ID::make()->sortable(),
            Text::make('Name')->sortable(),
            BelongsTo::make('Teacher', 'owner', User::class)->sortable(),
            Text::make('Code', 'join_code')->copyable(),
            Number::make('Students', 'members_count')->sortable(),
            Number::make('Sets', 'sets_count')->sortable(),
            DateTime::make('Created At')->sortable(),

            BelongsToMany::make('Students', 'members', User::class),
            BelongsToMany::make('Study Sets', 'sets', StudySet::class),
        ];
    }

    public static function authorizedToCreate(Request $request): bool
    {
        return false;
    }

    public function authorizedToUpdate(Request $request): bool
    {
        return false;
    }

    public function authorizedToReplicate(Request $request): bool
    {
        return false;
    }

    public function authorizedToAttachAny(NovaRequest $request, $model): bool
    {
        return false;
    }

    public function authorizedToAttach(NovaRequest $request, $model): bool
    {
        return false;
    }

    public function authorizedToDetach(NovaRequest $request, $model, $relationship): bool
    {
        return false;
    }
}
