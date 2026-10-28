<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class ProcurementRecord extends Model
{
    use HasFactory;

    protected $fillable = ['record_number', 'type', 'title', 'department_id', 'handler_id', 'status', 'created_by'];

    public function department() { return $this->belongsTo(Department::class); }
    public function handler() { return $this->belongsTo(User::class, 'handler_id'); }
    public function creator() { return $this->belongsTo(User::class, 'created_by'); }
    public function auditLogs() { return $this->hasMany(AuditLog::class); }
}
