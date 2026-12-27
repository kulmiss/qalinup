<?php

namespace App\Nova\Dashboards;

use App\Nova\Metrics;
use Laravel\Nova\Dashboards\Main as Dashboard;

class Main extends Dashboard
{
    /**
     * Overview: users, content, money and things waiting for an admin.
     *
     * @return array<int, \Laravel\Nova\Card>
     */
    public function cards(): array
    {
        return [
            // Users
            new Metrics\NewUsers,
            new Metrics\ActiveUsers,
            new Metrics\PremiumUsers,
            (new Metrics\UsersPerDay)->width('full'),

            // Money
            new Metrics\Revenue,
            new Metrics\ActiveSubscriptions,
            new Metrics\PaymentsByStatus,
            (new Metrics\RevenuePerDay)->width('full'),

            // Content
            new Metrics\NewStudySets,
            new Metrics\NewFlashcards,
            new Metrics\NewPosts,
            (new Metrics\StudySetsPerDay)->width('1/2'),
            (new Metrics\PostsPerDay)->width('1/2'),

            // Needs attention
            new Metrics\PendingReports,
            new Metrics\OpenSupportReports,
            new Metrics\TopTopics,
        ];
    }
}
