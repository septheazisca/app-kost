<?php

namespace App\Controllers\Api\Tenant;

use App\Controllers\BaseController;
use App\Libraries\AuthUser;
use App\Models\InvoiceModel;
use App\Models\PaymentModel;
use App\Models\TenantModel;

class PaymentController extends BaseController
{
    private const MAX_BYTES = 2097152; // 2 MB
    private const ALLOWED   = ['image/jpeg' => 'jpg', 'image/png' => 'png'];

    public function upload(int $invoiceId)
    {
        $tenantId = $this->tenantId();
        if (! $tenantId) {
            return api_error('Data penyewa tidak ditemukan', 404);
        }

        $invoice = (new InvoiceModel())->find($invoiceId);
        if (! $invoice || (int) $invoice['tenant_id'] !== $tenantId) {
            return api_error('Tagihan tidak ditemukan', 404);
        }
        if ($invoice['status'] === 'paid') {
            return api_error('Tagihan sudah lunas', 409);
        }
        if ($invoice['status'] === 'pending') {
            return api_error('Masih ada pembayaran yang menunggu verifikasi', 409);
        }

        $file = $this->request->getFile('proof');
        if (! $file || $file->getError() === UPLOAD_ERR_NO_FILE) {
            return api_error('Bukti transfer wajib diunggah', 422);
        }
        if (in_array($file->getError(), [UPLOAD_ERR_INI_SIZE, UPLOAD_ERR_FORM_SIZE], true)) {
            return api_error('Ukuran file maksimal 2 MB', 422);
        }
        if (! $file->isValid()) {
            return api_error('Upload gagal, coba lagi', 422);
        }
        if ($file->getSize() > self::MAX_BYTES) {
            return api_error('Ukuran file maksimal 2 MB', 422);
        }

        // Dicek dari isi file, bukan dari nama atau klaim klien
        $mime = $file->getMimeType();
        if (! isset(self::ALLOWED[$mime])) {
            return api_error('File harus berformat JPG atau PNG', 422);
        }
        if (@getimagesize($file->getTempName()) === false) {
            return api_error('File bukan gambar yang valid', 422);
        }

        $dir = WRITEPATH . 'uploads/proofs';
        if (! is_dir($dir) && ! mkdir($dir, 0775, true)) {
            return api_error('Gagal menyiapkan folder upload', 500);
        }

        $name = bin2hex(random_bytes(16)) . '.' . self::ALLOWED[$mime]; // nama diacak
        $file->move($dir, $name);

        $db = db_connect();
        try {
            $db->transException(true)->transStart();

            // Hanya berhasil bila status masih unpaid: mencegah dua upload bersamaan
            $db->table('invoices')->where('id', $invoiceId)->where('status', 'unpaid')
                ->update(['status' => 'pending']);
            if ($db->affectedRows() !== 1) {
                throw new \RuntimeException('Status tagihan sudah berubah');
            }

            $db->table('payments')->insert([
                'invoice_id'  => $invoiceId,
                'amount'      => $invoice['amount'], // nominal dari tagihan, bukan dari klien
                'proof_image' => $name,
                'status'      => 'pending',
            ]);
            $paymentId = $db->insertID();

            $db->transComplete();
        } catch (\Throwable $e) {
            $db->transRollback();
            @unlink($dir . '/' . $name);
            log_message('error', $e->getMessage());
            return api_error('Gagal menyimpan pembayaran, coba lagi', 409);
        }

        return api_ok(['payment_id' => $paymentId], 'Bukti transfer terkirim, menunggu verifikasi pemilik', 201);
    }

    public function index()
    {
        $tenantId = $this->tenantId();
        if (! $tenantId) {
            return api_error('Data penyewa tidak ditemukan', 404);
        }
        return api_ok((new PaymentModel())->listForTenant($tenantId));
    }

    public function proof(int $id)
    {
        $tenantId = $this->tenantId();
        $payment  = (new PaymentModel())->findWithTenant($id);

        // Bukti milik orang lain dijawab 404, sama seperti tagihan
        if (! $tenantId || ! $payment || (int) $payment['tenant_id'] !== $tenantId) {
            return api_error('Bukti tidak ditemukan', 404);
        }
        return api_proof_file($payment['proof_image']);
    }

    private function tenantId(): ?int
    {
        $tenant = (new TenantModel())->findByUserId((int) AuthUser::get()['id']);
        return $tenant ? (int) $tenant['id'] : null;
    }
}
