<?php

namespace App\Models;

use CodeIgniter\Model;

class DamageReportModel extends Model
{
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
}