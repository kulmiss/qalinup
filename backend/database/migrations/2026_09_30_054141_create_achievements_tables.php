<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('achievements', function (Blueprint $table) {
            $table->id();
            $table->string('key', 50)->unique();
            $table->string('title', 60);
            $table->string('description');
            $table->string('icon', 16);            // emoji
            $table->string('metric', 40)->index(); // what is counted
            $table->unsignedInteger('goal');       // how many
            $table->unsignedSmallInteger('position')->default(0);
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });

        Schema::create('user_achievements', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('achievement_id')->constrained()->cascadeOnDelete();
            $table->timestamp('unlocked_at');
            $table->unique(['user_id', 'achievement_id']);
        });

        // Achievement notifications have no "actor", and point at the badge.
        Schema::table('user_notifications', function (Blueprint $table) {
            $table->foreignId('actor_id')->nullable()->change();
            $table->foreignId('achievement_id')->nullable()->after('post_id')
                ->constrained()->cascadeOnDelete();
        });

        $rows = [
            ['first_set',        'First Set',        'Create your first flashcard set',        '🗂',  'sets_created',   1],
            ['set_collector',    'Set Collector',    'Create 5 flashcard sets',                '📚', 'sets_created',   5],
            ['set_builder',      'Set Builder',      'Create 10 flashcard sets',               '🏗️', 'sets_created',   10],
            ['set_master',       'Set Master',       'Create 25 flashcard sets',               '🎓', 'sets_created',   25],
            ['card_starter',     'Card Starter',     'Write 10 flashcards',                    '✏️', 'cards_created',  10],
            ['card_crafter',     'Card Crafter',     'Write 50 flashcards',                    '🃏', 'cards_created',  50],
            ['card_century',     'Century of Cards', 'Write 100 flashcards',                   '💯', 'cards_created',  100],
            ['card_legend',      'Card Legend',      'Write 500 flashcards',                   '🏛️', 'cards_created',  500],
            ['first_post',       'Say Hello',        'Share your first post',                  '👋', 'posts_created',  1],
            ['regular_voice',    'Regular Voice',    'Share 10 posts',                         '🗣️', 'posts_created',  10],
            ['community_pillar', 'Community Pillar', 'Share 50 posts',                         '🌟', 'posts_created',  50],
            ['snapshot',         'Snapshot',         'Post your first photo',                  '📸', 'photos_posted',  1],
            ['first_like',       'First Like',       'Get your first like from someone',       '❤️', 'likes_received', 1],
            ['rising_star',      'Rising Star',      'Get 10 likes on your posts',             '⭐', 'likes_received', 10],
            ['fan_favourite',    'Fan Favourite',    'Get 50 likes on your posts',             '🔥', 'likes_received', 50],
            ['crowd_favourite',  'Crowd Favourite',  'Get 100 likes on your posts',            '👑', 'likes_received', 100],
            ['kind_heart',       'Kind Heart',       "Like someone else's post",               '💙', 'likes_given',    1],
            ['cheerleader',      'Cheerleader',      'Give 25 likes',                          '📣', 'likes_given',    25],
            ['super_supporter',  'Super Supporter',  'Give 100 likes',                         '🤝', 'likes_given',    100],
            ['explorer',         'Explorer',         'Use 5 different topics in posts or sets', '🧭', 'topics_used',   5],
        ];

        foreach ($rows as $i => [$key, $title, $description, $icon, $metric, $goal]) {
            DB::table('achievements')->insert([
                'key'         => $key,
                'title'       => $title,
                'description' => $description,
                'icon'        => $icon,
                'metric'      => $metric,
                'goal'        => $goal,
                'position'    => $i,
                'is_active'   => true,
                'created_at'  => now(),
                'updated_at'  => now(),
            ]);
        }
    }

    public function down(): void
    {
        Schema::table('user_notifications', function (Blueprint $table) {
            $table->dropConstrainedForeignId('achievement_id');
        });
        Schema::dropIfExists('user_achievements');
        Schema::dropIfExists('achievements');
    }
};