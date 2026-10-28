<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class AuditLog extends Model
{
    protected $fillable = ['procurement_record_id', 'user_id', 'action', 'details', 'completed_at'];
    protected $casts = ['details' => 'array', 'completed_at' => 'datetime'];
    public function user() { return $this->belongsTo(User::class); }
}
