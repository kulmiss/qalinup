<?php

namespace App\Nova;

use App\Nova\Actions\ResolveReport;
use Illuminate\Contracts\Database\Eloquent\Builder;
use Laravel\Nova\Fields\Badge;
use Laravel\Nova\Fields\BelongsTo;
use Laravel\Nova\Fields\Code;
use Laravel\Nova\Fields\DateTime;
use Laravel\Nova\Fields\ID;
use Laravel\Nova\Fields\Text;
use Laravel\Nova\Fields\Textarea;
use Laravel\Nova\Http\Requests\NovaRequest;
use Laravel\Nova\Panel;

class SupportReport extends Resource
{
    public static $model = \App\Models\SupportReport::class;

    public static $title = 'note';

    public static $search = ['id', 'note', 'app_version', 'model'];

    /** Default sort on the index: newest first. */
    public static $defaultOrderField = 'created_at';

    public static $defaultOrderDirection = 'desc';

    public static function indexQuery(NovaRequest $request, Builder $query): Builder
    {
        return $query->with('user');
    }

    public function fields(NovaRequest $request): array
    {
        return [
            ID::make()->sortable(),

            Badge::make('Status')->map([
                'open'     => 'warning',
                'resolved' => 'success',
            ])->sortable(),

            BelongsTo::make('User', 'user', User::class)
                ->nullable()
                ->sortable(),

            Textarea::make('Note')
                ->rules('required', 'max:5000')
                ->alwaysShow(),

            Text::make('App', 'app_version')->sortable()->rules('nullable', 'max:32'),
            Text::make('Phone', 'model')->sortable()->rules('nullable', 'max:64'),
            Text::make('Platform', 'platform')->onlyOnDetail(),
            Text::make('Country', 'country')->onlyOnDetail(),

            DateTime::make('Sent', 'created_at')->sortable()->rules(self::dateRules()),

            new Panel('Diagnostics', $this->diagnosticsFields()),
        ];
    }

    protected function diagnosticsFields(): array
    {
        return [
            // Quick live state at the moment of the report.
            Text::make('Battery', fn() => $this->report('state.battery.level') !== null
                ? $this->report('state.battery.level') . '%  (' . $this->report('state.battery.state') . ')'
                : '—')->onlyOnDetail(),

            Text::make('Storage free', fn() => $this->report('state.storage.free_mb') !== null
                ? $this->report('state.storage.free_mb') . ' MB'
                : '—')->onlyOnDetail(),

            Text::make('Online', fn() => $this->report('state.connectivity') === true ? 'Yes' : 'No')
                ->onlyOnDetail(),

            Text::make('OS', fn() => trim(
                $this->report('device.platform', '') . ' ' . $this->report('device.os_version', '')
            ) ?: '—')->onlyOnDetail(),

            // Full device + state as pretty JSON.
            Code::make('Details', fn() => json_encode([
                'device' => $this->report('device'),
                'state'  => $this->report('state'),
            ], JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES))
                ->json()
                ->onlyOnDetail(),

            // Recent log lines.
            Code::make('Logs', fn() => $this->logs ?: 'No logs attached')
                ->onlyOnDetail(),
        ];
    }

    public function actions(NovaRequest $request): array
    {
        return [
            new ResolveReport,
        ];
    }



    public function lenses(NovaRequest $request): array
    {
        return [];
    }

    public function cards(NovaRequest $request): array
    {
        return [
            new Metrics\OpenSupportReports,
            (new Metrics\SupportByAppVersion)->width('2/3'),
        ];
    }

    public function filters(NovaRequest $request): array
    {
        return [
            new Filters\SupportStatus,
            new Filters\CreatedFrom,
            new Filters\CreatedUntil,
        ];
    }
}
