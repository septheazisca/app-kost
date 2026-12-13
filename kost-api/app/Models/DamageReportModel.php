<?php

namespace App\Models;

use CodeIgniter\Model;

class DamageReportModel extends Model
{
    public const STATUSES = ['submitted', 'in_review', 'in_progress', 'done', 'rejected'];

    protected $table         = 'damage_reports';
    protected $primaryKey    = 'id';
    protected $returnType    = 'array';
    protected $allowedFields = ['tenant_id', 'room_id', 'title', 'description', 'photo', 'status', 'owner_note'];

    public function listForTenant(int $tenantId): array
    {
        return $this->select(
            'damage_reports.id, damage_reports.title, damage_reports.description, damage_reports.status,
             damage_reports.owner_note, damage_reports.created_at, rooms.room_number'
        )
            ->join('rooms', 'rooms.id = damage_reports.room_id')
            ->where('damage_reports.tenant_id', $tenantId)
            ->orderBy('damage_reports.id', 'DESC')
            ->findAll();
    }

    /** status: 'open' = belum selesai/ditolak, atau salah satu status, atau null = semua */
    public function listForOwner(?string $status): array
    {
        $q = $this->ownerSelect();
        if ($status === 'open') {
            $q->whereNotIn('damage_reports.status', ['done', 'rejected']);
        } elseif (in_array($status, self::STATUSES, true)) {
            $q->where('damage_reports.status', $status);
        }

        return $q->orderBy("damage_reports.status IN ('done','rejected')", 'ASC', false)
            ->orderBy('damage_reports.id', 'DESC')
            ->findAll();
    }

    public function findForOwner(int $id): ?array
    {
        return $this->ownerSelect()->where('damage_reports.id', $id)->first();
    }

    private function ownerSelect()
    {
        return $this->select(
            'damage_reports.id, damage_reports.tenant_id, damage_reports.room_id, damage_reports.title,
             damage_reports.description, damage_reports.status, damage_reports.owner_note,
             damage_reports.created_at, tenants.full_name AS tenant_name, rooms.room_number,
             (SELECT e.id FROM expenses e WHERE e.damage_report_id = damage_reports.id LIMIT 1) AS expense_id',
            false
        )
            ->join('tenants', 'tenants.id = damage_reports.tenant_id')
            ->join('rooms', 'rooms.id = damage_reports.room_id');
    }
}