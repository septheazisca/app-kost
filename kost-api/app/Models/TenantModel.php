<?php

namespace App\Models;

use CodeIgniter\Model;

class TenantModel extends Model
{
    protected $table         = 'tenants';
    protected $primaryKey    = 'id';
    protected $returnType    = 'array';
    protected $allowedFields = [
        'user_id', 'full_name', 'phone', 'emergency_contact', 'marital_status',
        'room_id', 'move_in_date', 'move_out_date', 'is_active',
    ];

    public function listWithRoom(?string $status = null): array
    {
        $q = $this->baseSelect();
        if ($status === 'active') {
            $q->where('tenants.is_active', 1);
        } elseif ($status === 'inactive') {
            $q->where('tenants.is_active', 0);
        }

        return $q->orderBy('tenants.is_active', 'DESC')
            ->orderBy('tenants.full_name', 'ASC')
            ->findAll();
    }

    public function findDetail(int $id): ?array
    {
        return $this->baseSelect()->where('tenants.id', $id)->first();
    }

    public function findByUserId(int $userId): ?array
    {
        return $this->baseSelect()->where('tenants.user_id', $userId)->first();
    }

    private function baseSelect()
    {
        return $this->select(
            'tenants.id, tenants.user_id, tenants.full_name, tenants.phone, tenants.emergency_contact,
             tenants.marital_status, tenants.room_id, tenants.move_in_date, tenants.move_out_date,
             tenants.is_active, rooms.room_number, rooms.floor, rooms.monthly_price'
        )->join('rooms', 'rooms.id = tenants.room_id');
    }
}