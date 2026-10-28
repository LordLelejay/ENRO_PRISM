<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::table('procurement_records')->whereIn('status', ['Draft / New'])->update(['status' => 'Draft']);
        DB::table('procurement_records')->whereIn('status', ['In Progress / Pending', 'Under review', 'For budget check', 'In procurement'])->update(['status' => 'In Progress']);
        DB::table('procurement_records')->whereIn('status', ['On Hold / Suspended', 'Returned'])->update(['status' => 'On Hold']);
        DB::table('procurement_records')->whereIn('status', ['Resolved / Completed', 'Completed'])->update(['status' => 'Completed']);
    }

    public function down(): void
    {
        DB::table('procurement_records')->where('status', 'Draft')->update(['status' => 'Draft / New']);
        DB::table('procurement_records')->where('status', 'In Progress')->update(['status' => 'In Progress / Pending']);
        DB::table('procurement_records')->where('status', 'On Hold')->update(['status' => 'On Hold / Suspended']);
        DB::table('procurement_records')->where('status', 'Completed')->update(['status' => 'Resolved / Completed']);
    }
};
