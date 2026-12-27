<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Str;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('topics', function (Blueprint $table) {
            $table->id();
            $table->string('name', 40);
            $table->string('slug', 50)->unique();          // "exam-tips"
            $table->boolean('is_featured')->default(false); // shown first
            $table->boolean('is_active')->default(true);    // false = blocked
            $table->foreignId('created_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamps();
        });

        Schema::create('post_topic', function (Blueprint $table) {
            $table->foreignId('post_id')->constrained()->cascadeOnDelete();
            $table->foreignId('topic_id')->constrained()->cascadeOnDelete();
            $table->primary(['post_id', 'topic_id']);
            $table->index('topic_id'); // fast "all posts in #ExamTips"
        });

        // Starter topics, featured so they show first in the picker.
        $featured = [
            'Biology',
            'Chemistry',
            'Physics',
            'Maths',
            'English',
            'Somali',
            'Arabic',
            'Islamic Studies',
            'History',
            'Geography',
            'Business',
            'Computer Studies',
            'Exam Tips',
            'Past Papers',
            'National Exam',
            'Study Tips',
            'Study Group',
            'Motivation',
            'Question',
            'Notes',
        ];

        foreach ($featured as $name) {
            DB::table('topics')->insert([
                'name'        => $name,
                'slug'        => Str::slug($name),
                'is_featured' => true,
                'is_active'   => true,
                'created_at'  => now(),
                'updated_at'  => now(),
            ]);
        }

        // Limits (read through ResolvesAppConfig / the Config model).
        foreach (
            [
                ['post_max_topics', '3', 'Maximum topic tags per post.'],
                ['topic_max_length', '30', 'Maximum characters in a topic name.'],
            ] as [$key, $value, $description]
        ) {
            DB::table('configs')->updateOrInsert(
                ['key' => $key],
                ['value' => $value, 'description' => $description, 'created_at' => now(), 'updated_at' => now()],
            );
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('post_topic');
        Schema::dropIfExists('topics');
        DB::table('configs')->whereIn('key', ['post_max_topics', 'topic_max_length'])->delete();
    }
};
