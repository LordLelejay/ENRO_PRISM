<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void { Schema::create('procurement_records', function (Blueprint $table) { $table->id(); $table->string('record_number')->unique(); $table->enum('type', ['PPMP', 'PR']); $table->string('title'); $table->foreignId('department_id')->constrained(); $table->foreignId('handler_id')->nullable()->constrained('users'); $table->string('status'); $table->foreignId('created_by')->constrained('users'); $table->timestamps(); }); }
    public function down(): void { Schema::dropIfExists('procurement_records'); }
};
