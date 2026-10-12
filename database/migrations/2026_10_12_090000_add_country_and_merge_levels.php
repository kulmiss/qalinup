<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->string('country', 8)->nullable()->after('level')->index();
        });

        // Form 1 & 2 = Grade 9-10, Form 3 & 4 = Grade 11-12.
        DB::table('users')->whereIn('level', ['form1', 'form2'])->update(['level' => 'grade9_10']);
        DB::table('users')->whereIn('level', ['form3', 'form4'])->update(['level' => 'grade11_12']);
    }

    public function down(): void
    {
        DB::table('users')->where('level', 'grade9_10')->update(['level' => 'form1']);
        DB::table('users')->where('level', 'grade11_12')->update(['level' => 'form3']);
        DB::table('users')->where('level', 'grade8')->update(['level' => 'other']);

        Schema::table('users', function (Blueprint $table) {
            $table->dropIndex(['country']);
            $table->dropColumn('country');
        });
    }
};
