<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('support_reports', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->nullable()->constrained()->nullOnDelete();

            $table->text('note');                 // what the user typed
            $table->json('report')->nullable();   // device + state + logs

            // Pulled out of the report for quick filtering in Nova.
            $table->string('app_version', 32)->nullable();
            $table->string('platform', 16)->nullable();
            $table->string('model', 64)->nullable();

            $table->string('status', 16)->default('open'); // open / resolved
            $table->string('country', 2)->nullable();

            $table->timestamps();

            $table->index('status');
            $table->index('created_at');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('support_reports');
    }
};