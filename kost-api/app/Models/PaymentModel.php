<?php

namespace App\Models;

use CodeIgniter\Model;

class PaymentModel extends Model
{
    protected $table         = 'payments';
    protected $primaryKey    = 'id';
    protected $returnType    = 'array';
    protected $allowedFields = ['invoice_id', 'amount', 'proof_image', 'status', 'reject_reason', 'reviewed_at'];

    public function findWithTenant(int $id): ?array
    {
        return $this->select('payments.*, invoices.tenant_id')
            ->join('invoices', 'invoices.id = payments.invoice_id')
            ->where('payments.id', $id)
            ->first();
    }

    /** Semua percobaan pembayaran milik satu penyewa, terbaru dulu. */
    public function listForTenant(int $tenantId): array
    {
        return $this->select(
            'payments.id, payments.invoice_id, payments.amount, payments.status, payments.reject_reason,
         payments.created_at, payments.reviewed_at, invoices.period'
        )
            ->join('invoices', 'invoices.id = payments.invoice_id')
            ->where('invoices.tenant_id', $tenantId)
            ->orderBy('payments.id', 'DESC')
            ->findAll();
    }

    /** Daftar pembayaran untuk pemilik. Pending: terlama dulu (antrean), lainnya: terbaru dulu. */
    public function listForOwner(?string $status): array
    {
        $q = $this->ownerSelect();
        if (in_array($status, ['pending', 'approved', 'rejected'], true)) {
            $q->where('payments.status', $status);
        }

        return $status === 'pending'
            ? $q->orderBy('payments.id', 'ASC')->findAll()
            : $q->orderBy('payments.id', 'DESC')->findAll();
    }

    public function findForOwner(int $id): ?array
    {
        return $this->ownerSelect()->where('payments.id', $id)->first();
    }

    private function ownerSelect()
    {
        return $this->select(
            'payments.id, payments.invoice_id, payments.amount, payments.status, payments.reject_reason,
         payments.created_at, payments.reviewed_at, invoices.period, invoices.due_date,
         invoices.status AS invoice_status, tenants.full_name AS tenant_name, rooms.room_number'
        )
            ->join('invoices', 'invoices.id = payments.invoice_id')
            ->join('tenants', 'tenants.id = invoices.tenant_id')
            ->join('rooms', 'rooms.id = invoices.room_id');
    }
}
