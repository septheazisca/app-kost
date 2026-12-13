<?php

namespace App\Controllers\Api\Owner;

use App\Controllers\BaseController;
use App\Models\TenantModel;

class TenantController extends BaseController
{
    private TenantModel $model;

    public function __construct()
    {
        $this->model = new TenantModel();
    }

    public function index()
    {
        $status = $this->request->getGet('status');
        $status = in_array($status, ['active', 'inactive'], true) ? $status : null;

        return api_ok($this->model->listWithRoom($status));
    }

    public function show(int $id)
    {
        $tenant = $this->model->findDetail($id);
        if (! $tenant) {
            return api_error('Penyewa tidak ditemukan', 404);
        }
        return api_ok($tenant);
    }

    public function create()
    {
        $input = $this->request->getJSON(true) ?? [];
        [$err, $data] = $this->validateFields($input);
        if ($err) {
            return api_error($err, 422);
        }
        if ($err = $this->phoneTaken($data['phone'])) {
            return api_error($err, 422);
        }
        if ($err = $this->roomUnavailable((int) $data['room_id'])) {
            return api_error($err, 422);
        }

        $db = db_connect();
        try {
            $db->transException(true)->transStart();

            // Akun login: username dan password awal = nomor telepon
            $db->table('users')->insert([
                'username'             => $data['phone'],
                'password'             => password_hash($data['phone'], PASSWORD_BCRYPT),
                'role'                 => 'tenant',
                'must_change_password' => 1,
                'is_active'            => 1,
            ]);
            $userId = $db->insertID();

            $id = $this->model->insert($data + ['user_id' => $userId, 'is_active' => 1]);
            $db->transComplete();
        } catch (\Throwable $e) {
            log_message('error', $e->getMessage());
            return api_error('Gagal menyimpan penyewa. Pastikan kamar masih kosong dan nomor telepon belum terdaftar', 409);
        }

        return api_ok(
            $this->model->findDetail((int) $id),
            'Penyewa ditambahkan. Username dan password awal adalah nomor telepon',
            201
        );
    }

    public function update(int $id)
    {
        $tenant = $this->model->find($id);
        if (! $tenant) {
            return api_error('Penyewa tidak ditemukan', 404);
        }

        $input = $this->request->getJSON(true) ?? [];
        [$err, $data] = $this->validateFields($input);
        if ($err) {
            return api_error($err, 422);
        }
        if ($err = $this->phoneTaken($data['phone'], $id, (int) $tenant['user_id'])) {
            return api_error($err, 422);
        }

        if ((int) $tenant['is_active'] === 1) {
            if ((int) $data['room_id'] !== (int) $tenant['room_id']
                && ($err = $this->roomUnavailable((int) $data['room_id']))) {
                return api_error($err, 422);
            }
        } else {
            $data['room_id'] = (int) $tenant['room_id']; // penyewa nonaktif tidak pindah kamar
        }

        if ($tenant['move_out_date'] && $data['move_in_date'] > $tenant['move_out_date']) {
            return api_error('Tanggal masuk tidak boleh setelah tanggal keluar', 422);
        }

        $db = db_connect();
        try {
            $db->transException(true)->transStart();
            $this->model->update($id, $data);
            $db->table('users')->where('id', $tenant['user_id'])->update(['username' => $data['phone']]);
            $db->transComplete();
        } catch (\Throwable $e) {
            log_message('error', $e->getMessage());
            return api_error('Gagal memperbarui penyewa', 409);
        }

        return api_ok($this->model->findDetail($id), 'Penyewa diperbarui');
    }

    public function delete(int $id)
    {
        $tenant = $this->model->find($id);
        if (! $tenant) {
            return api_error('Penyewa tidak ditemukan', 404);
        }

        $db      = db_connect();
        $history = 0;
        foreach (['invoices', 'damage_reports', 'ratings'] as $table) {
            $history += $db->table($table)->where('tenant_id', $id)->countAllResults();
        }
        if ($history > 0) {
            return api_error('Penyewa punya riwayat tagihan/laporan, tidak bisa dihapus. Gunakan Checkout untuk menonaktifkan', 409);
        }

        try {
            $db->transException(true)->transStart();
            $this->model->delete($id);
            $db->table('users')->where('id', $tenant['user_id'])->delete();
            $db->transComplete();
        } catch (\Throwable $e) {
            log_message('error', $e->getMessage());
            return api_error('Gagal menghapus penyewa', 409);
        }

        return api_ok(null, 'Penyewa dihapus');
    }

    public function resetPassword(int $id)
    {
        $tenant = $this->model->find($id);
        if (! $tenant) {
            return api_error('Penyewa tidak ditemukan', 404);
        }
        if ((int) $tenant['is_active'] !== 1) {
            return api_error('Penyewa sudah nonaktif', 409);
        }

        db_connect()->table('users')->where('id', $tenant['user_id'])->update([
            'password'             => password_hash($tenant['phone'], PASSWORD_BCRYPT),
            'must_change_password' => 1,
        ]);

        return api_ok(null, 'Password dikembalikan ke nomor telepon');
    }

    public function checkout(int $id)
    {
        $tenant = $this->model->find($id);
        if (! $tenant) {
            return api_error('Penyewa tidak ditemukan', 404);
        }
        if ((int) $tenant['is_active'] !== 1) {
            return api_error('Penyewa sudah nonaktif', 409);
        }

        $input = $this->request->getJSON(true) ?? [];
        $date  = (string) ($input['move_out_date'] ?? '');
        if (! $this->validDate($date)) {
            return api_error('Tanggal keluar tidak valid (format YYYY-MM-DD)', 422);
        }
        if ($date < $tenant['move_in_date']) {
            return api_error('Tanggal keluar tidak boleh sebelum tanggal masuk', 422);
        }

        $db = db_connect();
        try {
            $db->transException(true)->transStart();
            $this->model->update($id, ['is_active' => 0, 'move_out_date' => $date]);
            $db->table('users')->where('id', $tenant['user_id'])->update(['is_active' => 0]);
            $db->transComplete();
        } catch (\Throwable $e) {
            log_message('error', $e->getMessage());
            return api_error('Gagal melakukan checkout', 500);
        }

        return api_ok($this->model->findDetail($id), 'Checkout berhasil, kamar kembali kosong');
    }

    // ---------- helper ----------

    private function phoneTaken(string $phone, ?int $tenantId = null, ?int $userId = null): ?string
    {
        $t = db_connect()->table('tenants')->where('phone', $phone);
        if ($tenantId) {
            $t->where('id !=', $tenantId);
        }
        $u = db_connect()->table('users')->where('username', $phone);
        if ($userId) {
            $u->where('id !=', $userId);
        }

        return ($t->countAllResults() > 0 || $u->countAllResults() > 0)
            ? 'Nomor telepon sudah terdaftar'
            : null;
    }

    private function roomUnavailable(int $roomId): ?string
    {
        $db = db_connect();
        if ($db->table('rooms')->where('id', $roomId)->countAllResults() === 0) {
            return 'Kamar tidak ditemukan';
        }
        $taken = $db->table('tenants')->where('room_id', $roomId)->where('is_active', 1)->countAllResults();
        return $taken > 0 ? 'Kamar sudah ditempati penyewa lain' : null;
    }

    private function validDate(string $d): bool
    {
        $dt = \DateTime::createFromFormat('Y-m-d', $d);
        return $dt !== false && $dt->format('Y-m-d') === $d;
    }

    /** @return array{0: ?string, 1: array} */
    private function validateFields(array $input): array
    {
        $name      = trim((string) ($input['full_name'] ?? ''));
        $phone     = preg_replace('/\D+/', '', (string) ($input['phone'] ?? ''));
        $emergency = trim((string) ($input['emergency_contact'] ?? ''));
        $marital   = $input['marital_status'] ?? 'single';
        $roomId    = filter_var($input['room_id'] ?? null, FILTER_VALIDATE_INT);
        $moveIn    = (string) ($input['move_in_date'] ?? '');

        if ($name === '') {
            return ['Nama lengkap wajib diisi', []];
        }
        if (mb_strlen($name) > 100) {
            return ['Nama maksimal 100 karakter', []];
        }
        if (! preg_match('/^\d{9,15}$/', $phone)) {
            return ['Nomor telepon harus 9-15 digit angka', []];
        }
        if (mb_strlen($emergency) > 100) {
            return ['Kontak darurat maksimal 100 karakter', []];
        }
        if (! in_array($marital, ['single', 'married', 'divorced', 'widowed'], true)) {
            return ['Status pernikahan tidak valid', []];
        }
        if ($roomId === false || $roomId < 1) {
            return ['Kamar wajib dipilih', []];
        }
        if (! $this->validDate($moveIn)) {
            return ['Tanggal masuk tidak valid (format YYYY-MM-DD)', []];
        }

        return [null, [
            'full_name'         => $name,
            'phone'             => $phone,
            'emergency_contact' => $emergency === '' ? null : $emergency,
            'marital_status'    => $marital,
            'room_id'           => $roomId,
            'move_in_date'      => $moveIn,
        ]];
    }
}