<?php

namespace App\Controllers\Api\Tenant;

use App\Controllers\BaseController;
use App\Libraries\AuthUser;
use App\Models\InvoiceModel;
use App\Models\TenantModel;

class InvoiceController extends BaseController
{
    // tenant_id selalu dari token, bukan dari request
    private function tenantId(): ?int
    {
        $tenant = (new TenantModel())->findByUserId((int) AuthUser::get()['id']);
        return $tenant ? (int) $tenant['id'] : null;
    }

    public function index()
    {
        $tenantId = $this->tenantId();
        if (! $tenantId) {
            return api_error('Data penyewa tidak ditemukan', 404);
        }
        return api_ok((new InvoiceModel())->listForTenant($tenantId));
    }

    public function show(int $id)
    {
        $tenantId = $this->tenantId();
        $invoice  = (new InvoiceModel())->findDetail($id);

        // Tagihan milik orang lain dijawab 404 supaya keberadaannya tidak bocor
        if (! $tenantId || ! $invoice || (int) $invoice['tenant_id'] !== $tenantId) {
            return api_error('Tagihan tidak ditemukan', 404);
        }
        return api_ok($invoice);
    }
}