<?php

namespace App\Controllers\Api\Tenant;

use App\Controllers\BaseController;
use App\Libraries\AuthUser;
use App\Libraries\ImageUpload;
use App\Models\DamageReportModel;
use App\Models\TenantModel;

class DamageReportController extends BaseController
{
    private function tenant(): ?array
    {
        // tenant_id dan room_id selalu dari token, bukan dari request
        return (new TenantModel())->findByUserId((int) AuthUser::get()['id']);
    }

    public function index()
    {
        $tenant = $this->tenant();
        if (! $tenant) {
            return api_error('Data penyewa tidak ditemukan', 404);
        }
        return api_ok((new DamageReportModel())->listForTenant((int) $tenant['id']));
    }

    public function create()
    {
        $tenant = $this->tenant();
        if (! $tenant) {
            return api_error('Data penyewa tidak ditemukan', 404);
        }

        $title       = trim((string) $this->request->getPost('title'));
        $description = trim((string) $this->request->getPost('description'));

        if ($title === '' || mb_strlen($title) > 150) {
            return api_error('Judul wajib diisi (maksimal 150 karakter)', 422);
        }
        if ($description === '') {
            return api_error('Deskripsi wajib diisi', 422);
        }
        if (mb_strlen($description) > 2000) {
            return api_error('Deskripsi maksimal 2000 karakter', 422);
        }

        [$err, $filename] = ImageUpload::store($this->request->getFile('photo'), 'damages', 'Foto kerusakan');
        if ($err) {
            return api_error($err, 422);
        }

        $model = new DamageReportModel();
        try {
            $id = $model->insert([
                'tenant_id'   => $tenant['id'],
                'room_id'     => $tenant['room_id'],
                'title'       => $title,
                'description' => $description,
                'photo'       => $filename,
                'status'      => 'submitted',
            ]);
        } catch (\Throwable $e) {
            @unlink(WRITEPATH . 'uploads/damages/' . $filename);
            log_message('error', $e->getMessage());
            return api_error('Gagal menyimpan laporan, coba lagi', 500);
        }

        return api_ok(['id' => $id], 'Laporan terkirim', 201);
    }

    public function photo(int $id)
    {
        $tenant = $this->tenant();
        $report = (new DamageReportModel())->find($id);

        // Laporan milik orang lain dijawab 404
        if (! $tenant || ! $report || (int) $report['tenant_id'] !== (int) $tenant['id']) {
            return api_error('Laporan tidak ditemukan', 404);
        }
        return api_image_file('damages', $report['photo']);
    }
}