<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('payments', function (Blueprint $table) {
            // Our own id sent to Waafi; the webhook sends it back so we can match it.
            $table->string('reference_id', 40)->nullable()->unique()->after('transaction_id');
        });
    }

    public function down(): void
    {
        Schema::table('payments', function (Blueprint $table) {
            $table->dropUnique(['reference_id']);
            $table->dropColumn('reference_id');
        });
    }
};
