<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void { Schema::table('users', function (Blueprint $table) { $table->foreignId('department_id')->nullable()->constrained(); $table->string('role')->default('viewer'); }); }
    public function down(): void { Schema::table('users', function (Blueprint $table) { $table->dropConstrainedForeignId('department_id'); $table->dropColumn('role'); }); }
};
