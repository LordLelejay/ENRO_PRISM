<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\AuditLog;
use App\Models\ProcurementRecord;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class ProcurementRecordController extends Controller
{
    public function index(Request $request)
    {
        $records = ProcurementRecord::with(['department', 'handler'])
            ->when($request->search, fn ($query, $search) => $query->where(fn ($q) => $q->where('record_number', 'like', "%{$search}%")->orWhere('title', 'like', "%{$search}%")))
            ->when($request->status, fn ($query, $status) => $query->where('status', $status))
            ->latest('updated_at')->paginate(20);
        return response()->json($records);
    }

    public function store(Request $request)
    {
        $data = $request->validate(['type' => ['required', Rule::in(['PPMP', 'PR'])], 'title' => ['required', 'string', 'max:255'], 'department_id' => ['required', 'exists:departments,id'], 'handler_id' => ['nullable', 'exists:users,id']]);
        $data['record_number'] = $data['type'].'-'.now()->year.'-'.str_pad((string) (ProcurementRecord::count() + 1), 4, '0', STR_PAD_LEFT);
        $data['status'] = 'Draft';
        $data['created_by'] = $request->user()->id;
        $record = ProcurementRecord::create($data);
        $this->log($record, $request->user()->id, 'created', [
            'activity' => 'Record created',
            'office' => $record->department->name,
            'message' => 'New procurement record created.',
        ]);
        return response()->json($record->load(['department', 'handler']), 201);
    }

    public function show(ProcurementRecord $record)
    {
        return response()->json($record->load(['department', 'handler', 'auditLogs.user']));
    }

    public function update(Request $request, ProcurementRecord $record)
    {
        $data = $request->validate(['status' => ['required', Rule::in(['Draft', 'In Progress', 'On Hold', 'Completed'])], 'handler_id' => ['nullable', 'exists:users,id'], 'activity' => ['nullable', 'string', 'max:255'], 'office' => ['nullable', 'string', 'max:255'], 'note' => ['nullable', 'string', 'max:1000']]);
        $previousUpdate = $record->auditLogs()->latest('created_at')->first();
        if ($previousUpdate && $previousUpdate->completed_at === null) {
            $previousUpdate->update(['completed_at' => now()]);
        }
        $record->update(collect($data)->only(['status', 'handler_id'])->toArray());
        $this->log($record, $request->user()->id, 'updated', [
            'activity' => $data['activity'] ?: 'Status update',
            'office' => $data['office'] ?: $record->department->name,
            'message' => $data['note'] ?: 'Record status updated',
        ], $data['status'] === 'Completed' ? now() : null);
        return response()->json($record->load(['department', 'handler']));
    }

    private function log(ProcurementRecord $record, int $userId, string $action, array $details, $completedAt = null): void
    {
        AuditLog::create(['procurement_record_id' => $record->id, 'user_id' => $userId, 'action' => $action, 'details' => $details, 'completed_at' => $completedAt]);
    }
}
