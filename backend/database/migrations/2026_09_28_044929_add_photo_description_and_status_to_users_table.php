<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->text('photo')->nullable()->after('email');
            $table->text('description')->nullable()->after('photo');
            $table->string('status')->default('active')->after('description'); // Change default as needed
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn(['photo', 'description', 'status']);
        });
    }
};
