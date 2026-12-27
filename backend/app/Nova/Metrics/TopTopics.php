<?php

namespace App\Nova\Metrics;

use Illuminate\Support\Facades\DB;
use Laravel\Nova\Http\Requests\NovaRequest;
use Laravel\Nova\Metrics\Partition;
use Laravel\Nova\Metrics\PartitionResult;

class TopTopics extends Partition
{
    use CachesForFiveMinutes;

    public $name = 'Top Topics (posts + sets)';

    public function calculate(NovaRequest $request): PartitionResult
    {
        $posts = DB::table('post_topic')->select('topic_id');
        $sets  = DB::table('study_set_topic')->select('topic_id');

        $rows = DB::query()
            ->fromSub($posts->unionAll($sets), 'tagged')
            ->join('topics', 'topics.id', '=', 'tagged.topic_id')
            ->select('topics.name', DB::raw('COUNT(*) as total'))
            ->groupBy('topics.name')
            ->orderByDesc('total')
            ->limit(8)
            ->pluck('total', 'name')
            ->map(fn ($n) => (int) $n)
            ->all();

        return $this->result($rows);
    }
}
