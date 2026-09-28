<?php

// database/migrations/xxxx_xx_xx_xxxxxx_create_study_sets_table.php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('study_sets', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();

            $table->string('title');
            $table->text('description')->nullable();

            // Matches the Flutter options
            $table->string('visible_to')->default('everyone');   // everyone | just_me | people_with_link
            $table->string('editable_by')->default('just_me');   // just_me | people_with_permission

            $table->timestamps();
            $table->softDeletes(); // recommended
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('study_sets');
    }
};
