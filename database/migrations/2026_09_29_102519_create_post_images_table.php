<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('post_images', function (Blueprint $table) {
            $table->id();
            $table->foreignId('post_id')->constrained()->cascadeOnDelete();
            $table->string('path');
            $table->unsignedTinyInteger('position')->default(0);
            $table->timestamps();

            $table->index(['post_id', 'position']);
        });

        // Move every existing single image into the new table.
        DB::table('posts')->whereNotNull('image_path')->orderBy('id')
            ->each(function ($post) {
                DB::table('post_images')->insert([
                    'post_id'    => $post->id,
                    'path'       => $post->image_path,
                    'position'   => 0,
                    'created_at' => $post->created_at,
                    'updated_at' => $post->created_at,
                ]);
            });
    }

    public function down(): void
    {
        Schema::dropIfExists('post_images');
    }
};