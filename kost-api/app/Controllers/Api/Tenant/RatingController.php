<?php

namespace App\Controllers\Api\Tenant;

use App\Controllers\BaseController;
use App\Libraries\AuthUser;
use App\Models\RatingModel;
use App\Models\TenantModel;

class RatingController extends BaseController
{
    // tenant_id selalu dari token, periode selalu dari server
    private function tenant(): ?array
    {
        return (new TenantModel())->findByUserId((int) AuthUser::get()['id']);
    }

    public function index()
    {
        $tenant = $this->tenant();
        if (! $tenant) {
            return api_error('Data penyewa tidak ditemukan', 404);
        }

        $ratings = (new RatingModel())->listForTenant((int) $tenant['id']);
        $period  = date('Y-m');

        return api_ok([
            'period'        => $period,
            'already_rated' => in_array($period, array_column($ratings, 'period'), true),
            'ratings'       => $ratings,
        ]);
    }

    public function create()
    {
        $tenant = $this->tenant();
        if (! $tenant) {
            return api_error('Data penyewa tidak ditemukan', 404);
        }
        if ((int) $tenant['is_active'] !== 1) {
            return api_error('Akun penyewa tidak aktif', 403);
        }

        $input   = $this->request->getJSON(true) ?? [];
        $score   = filter_var($input['score'] ?? null, FILTER_VALIDATE_INT);
        $comment = trim((string) ($input['comment'] ?? ''));

        if ($score === false || $score < 1 || $score > 5) {
            return api_error('Skor harus 1 sampai 5', 422);
        }
        if (mb_strlen($comment) > 1000) {
            return api_error('Komentar maksimal 1000 karakter', 422);
        }

        $model  = new RatingModel();
        $period = date('Y-m');

        if ($model->where('tenant_id', $tenant['id'])->where('period', $period)->countAllResults() > 0) {
            return api_error('Kamu sudah memberi rating bulan ini', 409);
        }

        try {
            $id = $model->insert([
                'tenant_id' => $tenant['id'],
                'period'    => $period,
                'score'     => $score,
                'comment'   => $comment === '' ? null : $comment,
            ]);
        } catch (\Throwable $e) {
            // unique key (tenant_id, period) sebagai jaring pengaman
            log_message('error', $e->getMessage());
            return api_error('Kamu sudah memberi rating bulan ini', 409);
        }
        if (! $id) {
            return api_error('Gagal menyimpan rating', 409);
        }

        return api_ok(['id' => $id], 'Terima kasih atas penilaianmu', 201);
    }
}