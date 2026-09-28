<?php

namespace App\Nova;

use App\Nova\Filters\PostVisibility;
use Illuminate\Contracts\Database\Eloquent\Builder;   // ← required
use Illuminate\Support\Str;
use Laravel\Nova\Fields\BelongsTo;
use Laravel\Nova\Fields\DateTime;
use Laravel\Nova\Fields\ID;
use Laravel\Nova\Fields\Image;
use Laravel\Nova\Fields\Select;
use Laravel\Nova\Fields\Text;
use Laravel\Nova\Fields\Textarea;
use Laravel\Nova\Http\Requests\NovaRequest;

class Post extends Resource
{
    /**
     * @var class-string<\App\Models\Post>
     */
    public static $model = \App\Models\Post::class;

    /**
     * @var array
     */
    public static $search = ['id', 'body'];

    public static function label(): string
    {
        return 'Posts';
    }

    /** Shown in relations, breadcrumbs and search results. */
    public function title(): string
    {
        return $this->body
            ? Str::limit($this->body, 40)
            : "Post #{$this->id} (image)";
    }

    public static function indexQuery(NovaRequest $request, Builder $query): Builder
    {
        /** @var \Illuminate\Database\Eloquent\Builder $query */

        // Author eager-loaded so the index doesn't run a query per row.
        $query->with('user');

        // Newest first, unless the admin clicked a column to sort.
        if (empty($request->query('orderBy'))) {
            $query->getQuery()->orders = [];
            $query->orderByDesc('created_at');
        }

        return $query;
    }

    public function fields(NovaRequest $request): array
    {
        return [
            ID::make()->sortable(),

            BelongsTo::make('Author', 'user', User::class)
                ->sortable()
                ->searchable(),

            // Short preview on the index; full text on the detail page.
            Text::make('Body', fn() => Str::limit($this->body ?? '', 60))
                ->onlyOnIndex(),

            Textarea::make('Body')
                ->rules('nullable', 'string', 'max:1000')
                ->alwaysShow()
                ->hideFromIndex(),

            Image::make('Image', 'image_path')
                ->disk('public')
                ->path('posts')
                ->rules('nullable', 'image', 'mimes:jpg,jpeg,png,webp', 'max:5120')
                ->prunable()        // deleting the image in Nova removes the file too
                ->nullable(),

            Select::make('Visibility', 'visible_to')
                ->options([
                    'everyone'         => 'Public',
                    'people_with_link' => 'Anyone with link',
                    'just_me'          => 'Only me',
                ])
                ->displayUsingLabels()
                ->default('everyone')
                ->rules('required', 'in:everyone,people_with_link,just_me')
                ->sortable()
                ->filterable(),

            DateTime::make('Created', 'created_at')
                ->sortable()
                ->exceptOnForms(),

            DateTime::make('Updated', 'updated_at')
                ->onlyOnDetail(),
        ];
    }

    public function filters(NovaRequest $request): array
    {
        return [new PostVisibility];
    }
}
