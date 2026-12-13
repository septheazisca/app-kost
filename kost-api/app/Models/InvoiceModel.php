<?php

namespace App\Models;

use CodeIgniter\Model;

class InvoiceModel extends Model
{
    protected $table         = 'invoices';
    protected $primaryKey    = 'id';
    protected $returnType    = 'array';
    protected $allowedFields = ['tenant_id', 'room_id', 'period', 'amount', 'due_date', 'status', 'paid_at'];

    public function listForOwner(?string $period, ?string $status): array
    {
        $q = $this->baseSelect();
        if ($period) {
            $q->where('invoices.period', $period);
        }
        if ($status === 'late') {
            $q->where('invoices.status', 'unpaid')->where('invoices.due_date <', date('Y-m-d'));
        } elseif (in_array($status, ['unpaid', 'pending', 'paid'], true)) {
            $q->where('invoices.status', $status);
        }

        return $q->orderBy('invoices.period', 'DESC')
            ->orderBy('rooms.room_number', 'ASC')
            ->findAll();
    }

    public function listForTenant(int $tenantId): array
    {
        return $this->baseSelect()
            ->where('invoices.tenant_id', $tenantId)
            ->orderBy('invoices.period', 'DESC')
            ->findAll();
    }

    public function findDetail(int $id): ?array
    {
        $invoice = $this->baseSelect()->where('invoices.id', $id)->first();
        if (! $invoice) {
            return null;
        }

        $invoice['payments'] = $this->db->table('payments')
            ->select('id, amount, status, reject_reason, created_at, reviewed_at')
            ->where('invoice_id', $id)
            ->orderBy('id', 'DESC')
            ->get()->getResultArray();

        return $invoice;
    }

    /** "Telat" dihitung (unpaid dan lewat jatuh tempo), tidak disimpan. */
    private function baseSelect()
    {
        $today = $this->db->escape(date('Y-m-d'));

        return $this->select(
            "invoices.id, invoices.tenant_id, invoices.room_id, invoices.period, invoices.amount,
             invoices.due_date, invoices.status, invoices.paid_at,
             (invoices.status = 'unpaid' AND invoices.due_date < $today) AS is_late,
             tenants.full_name AS tenant_name, rooms.room_number",
            false
        )
            ->join('tenants', 'tenants.id = invoices.tenant_id')
            ->join('rooms', 'rooms.id = invoices.room_id');
    }
}