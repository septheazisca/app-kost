<?php

namespace App\Models;

use CodeIgniter\Model;

class RatingModel extends Model
{
    protected $table         = 'ratings';
    protected $primaryKey    = 'id';
    protected $returnType    = 'array';
    protected $allowedFields = ['tenant_id', 'period', 'score', 'comment'];

    public function listForTenant(int $tenantId): array
    {
        return $this->select('id, period, score, comment, created_at')
            ->where('tenant_id', $tenantId)
            ->orderBy('period', 'DESC')
            ->findAll();
    }

    public function listForOwner(): array
    {
        return $this->select(
            'ratings.id, ratings.period, ratings.score, ratings.comment, ratings.created_at,
             tenants.full_name AS tenant_name, rooms.room_number'
        )
            ->join('tenants', 'tenants.id = ratings.tenant_id')
            ->join('rooms', 'rooms.id = tenants.room_id')
            ->orderBy('ratings.id', 'DESC')
            ->findAll();
    }

    /** @return array{average: ?float, count: int} */
    public function stats(): array
    {
        $row = $this->db->table('ratings')
            ->select('AVG(score) AS average, COUNT(*) AS total')
            ->get()->getRowArray();

        return [
            'average' => $row['average'] === null ? null : round((float) $row['average'], 1),
            'count'   => (int) $row['total'],
        ];
    }
}