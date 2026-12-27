<?php

namespace App\Nova;

use App\Nova\Filters\ModerationStatus;
use App\Nova\Filters\PostVisibility;
use Illuminate\Contracts\Database\Eloquent\Builder;
use Illuminate\Support\Str;
use Laravel\Nova\Fields\Badge;
use Laravel\Nova\Fields\BelongsTo;
use Laravel\Nova\Fields\BelongsToMany;
use Laravel\Nova\Fields\DateTime;
use Laravel\Nova\Fields\ID;
use Laravel\Nova\Fields\Image;
use Laravel\Nova\Fields\MorphMany;
use Laravel\Nova\Fields\Number;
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

    /**
     * Admins see everything, including auto-hidden / removed (trashed)
     * posts — the Moderation badge shows which is which.
     */
    public static function indexQuery(NovaRequest $request, Builder $query): Builder
    {
        /** @var \Illuminate\Database\Eloquent\Builder $query */
        $query->withTrashed()
            ->with('user')
            ->withCount([
                'likes',
                'images',
                'reports as pending_reports_count' => fn($q) => $q->where('status', 'pending'),
            ]);

        // Newest first, unless the admin clicked a column to sort.
        if (empty($request->query('orderBy'))) {
            $query->getQuery()->orders = [];
            $query->orderByDesc('created_at');
        }

        return $query;
    }

    public static function detailQuery(NovaRequest $request, Builder $query): Builder
    {
        /** @var \Illuminate\Database\Eloquent\Builder $query */
        $query = parent::detailQuery($request, $query);

        return $query->withCount([
            'likes',
            'images',
            'reports as pending_reports_count' => fn($q) => $q->where('status', 'pending'),
        ]);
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

            // First photo (mirror of post_images[0]); read-only so it can't
            // drift from the gallery.
            Image::make('First photo', 'image_path')
                ->disk('public')
                ->readonly(),

            Number::make('Photos', fn() => (int) ($this->resource->images_count ?? 0))
                ->exceptOnForms(),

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

            Number::make('Likes', fn() => (int) ($this->resource->likes_count ?? 0))
                ->exceptOnForms(),

            DateTime::make('Auto-hidden at', 'auto_hidden_at')
                ->onlyOnDetail(),

            BelongsToMany::make('Topics', 'topics', Topic::class),

            MorphMany::make('Reports', 'reports', Report::class),

            DateTime::make('Created', 'created_at')
                ->sortable()
                ->exceptOnForms(),

            DateTime::make('Updated', 'updated_at')
                ->onlyOnDetail(),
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
        /** @var \App\Models\Post $post */
        $post = $this->resource;

        if ($post->trashed()) {
            return $post->auto_hidden_at ? 'Auto-hidden' : 'Removed';
        }

        return $this->pendingReports() > 0 ? 'Reported' : 'Active';
    }

    protected function pendingReports(): int
    {
        /** @var \App\Models\Post $post */
        $post = $this->resource;

        // Loaded by index/detail query; falls back to a query elsewhere.
        return (int) ($post->pending_reports_count
            ?? $post->reports()->where('status', 'pending')->count());
    }

    public function filters(NovaRequest $request): array
    {
        return [
            new PostVisibility,
            new ModerationStatus,
            new Filters\TopicFilter,
            new Filters\CreatedFrom,
            new Filters\CreatedUntil,
        ];
    }

    public function cards(NovaRequest $request): array
    {
        return [
            new Metrics\NewPosts,
            (new Metrics\PostsPerDay)->width('2/3'),
            new Metrics\TopTopics,
        ];
    }
}
