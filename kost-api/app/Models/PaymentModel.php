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
}