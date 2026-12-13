<?php

namespace App\Models;

use CodeIgniter\Model;

class RoomModel extends Model
{
    protected $table         = 'rooms';
    protected $primaryKey    = 'id';
    protected $returnType    = 'array';
    protected $allowedFields = ['room_number', 'floor', 'monthly_price', 'note'];

    /** Daftar kamar + penghuni aktif. Status dihitung, bukan disimpan. */
    public function listWithStatus(?string $status = null): array
    {
        $q = $this->withTenant();
        if ($status === 'vacant') {
            $q->where('t.id IS NULL');
        } elseif ($status === 'occupied') {
            $q->where('t.id IS NOT NULL');
        }

        $rows = $q->orderBy('rooms.floor', 'ASC')
            ->orderBy('LENGTH(rooms.room_number)', 'ASC', false)
            ->orderBy('rooms.room_number', 'ASC')
            ->findAll();

        foreach ($rows as &$row) {
            $row['status'] = $row['tenant_id'] ? 'occupied' : 'vacant';
        }
        return $rows;
    }

    /** Detail satu kamar lengkap dengan daftar fasilitas. */
    public function findDetail(int $id): ?array
    {
        $room = $this->withTenant()->where('rooms.id', $id)->first();
        if (! $room) {
            return null;
        }

        $room['status']     = $room['tenant_id'] ? 'occupied' : 'vacant';
        $room['facilities'] = $this->db->table('room_facilities rf')
            ->select('f.id, f.name')
            ->join('facilities f', 'f.id = rf.facility_id')
            ->where('rf.room_id', $id)
            ->orderBy('f.name')
            ->get()->getResultArray();

        return $room;
    }

    /** Ganti seluruh fasilitas kamar dengan daftar baru. */
    public function syncFacilities(int $roomId, array $facilityIds): void
    {
        $this->db->table('room_facilities')->where('room_id', $roomId)->delete();

        if ($facilityIds) {
            $rows = array_map(
                fn ($fid) => ['room_id' => $roomId, 'facility_id' => $fid],
                $facilityIds
            );
            $this->db->table('room_facilities')->insertBatch($rows);
        }
    }

    /** Kamar kosong + fasilitas, untuk dilihat penyewa (tanpa data penghuni). */
    public function vacantWithFacilities(): array
    {
        $rooms = $this->listWithStatus('vacant');
        if (! $rooms) {
            return [];
        }

        $rows = $this->db->table('room_facilities rf')
            ->select('rf.room_id, f.id, f.name')
            ->join('facilities f', 'f.id = rf.facility_id')
            ->whereIn('rf.room_id', array_column($rooms, 'id'))
            ->orderBy('f.name')
            ->get()->getResultArray();

        $map = [];
        foreach ($rows as $r) {
            $map[$r['room_id']][] = ['id' => $r['id'], 'name' => $r['name']];
        }

        return array_map(fn ($room) => [
            'id'            => $room['id'],
            'room_number'   => $room['room_number'],
            'floor'         => $room['floor'],
            'monthly_price' => $room['monthly_price'],
            'note'          => $room['note'],
            'facilities'    => $map[$room['id']] ?? [],
        ], $rooms);
    }

    private function withTenant()
    {
        return $this->select('rooms.id, rooms.room_number, rooms.floor, rooms.monthly_price, rooms.note, t.id AS tenant_id, t.full_name AS tenant_name')
            ->join('tenants t', 't.room_id = rooms.id AND t.is_active = 1', 'left');
    }
}