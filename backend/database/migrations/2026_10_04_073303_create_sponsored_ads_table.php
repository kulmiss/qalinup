<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('sponsored_ads', function (Blueprint $table) {
            $table->id();
            $table->string('advertiser');
            $table->string('logo')->nullable();      // path on public disk
            $table->string('title');
            $table->text('body')->nullable();
            $table->string('image')->nullable();     // path on public disk
            $table->string('cta_label')->default('Learn more');
            $table->string('url');
            $table->boolean('active')->default(true);
            $table->unsignedSmallInteger('priority')->default(0); // higher = picked first
            $table->timestamp('starts_at')->nullable();
            $table->timestamp('ends_at')->nullable();
            $table->unsignedBigInteger('impressions')->default(0);
            $table->unsignedBigInteger('clicks')->default(0);
            $table->timestamps();

            $table->index(['active', 'starts_at', 'ends_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('sponsored_ads');
    }
};