<?php

namespace App\Controllers\Api\Owner;

use App\Controllers\BaseController;
use App\Models\FacilityModel;

class FacilityController extends BaseController
{
    private FacilityModel $model;

    public function __construct()
    {
        $this->model = new FacilityModel();
    }

    public function index()
    {
        $category = $this->request->getGet('category');

        $q = $this->model->select(
            'facilities.*, (SELECT COUNT(*) FROM room_facilities rf WHERE rf.facility_id = facilities.id) AS used_count',
            false
        );
        if (in_array($category, ['room', 'common'], true)) {
            $q->where('facilities.category', $category);
        }

        return api_ok($q->orderBy('facilities.name')->findAll());
    }

    public function create()
    {
        $input = $this->request->getJSON(true) ?? [];
        if ($err = $this->validateInput($input)) {
            return api_error($err, 422);
        }

        $id = $this->model->insert([
            'name'     => trim($input['name']),
            'category' => $input['category'],
        ]);

        return api_ok($this->model->find($id), 'Fasilitas ditambahkan', 201);
    }

    public function update(int $id)
    {
        $facility = $this->model->find($id);
        if (! $facility) {
            return api_error('Fasilitas tidak ditemukan', 404);
        }

        $input = $this->request->getJSON(true) ?? [];
        if ($err = $this->validateInput($input, $id)) {
            return api_error($err, 422);
        }

        // Fasilitas kamar yang sedang dipakai tidak boleh dipindah ke kategori "common"
        if ($facility['category'] === 'room' && $input['category'] === 'common') {
            $used = $this->usedCount($id);
            if ($used > 0) {
                return api_error("Fasilitas masih dipakai $used kamar, tidak bisa diubah ke kategori bersama", 409);
            }
        }

        $this->model->update($id, [
            'name'     => trim($input['name']),
            'category' => $input['category'],
        ]);

        return api_ok($this->model->find($id), 'Fasilitas diperbarui');
    }

    public function delete(int $id)
    {
        if (! $this->model->find($id)) {
            return api_error('Fasilitas tidak ditemukan', 404);
        }

        $used = $this->usedCount($id);
        if ($used > 0) {
            return api_error("Fasilitas masih dipakai $used kamar, lepaskan dari kamar dulu", 409);
        }

        $this->model->delete($id);
        return api_ok(null, 'Fasilitas dihapus');
    }

    private function usedCount(int $id): int
    {
        return db_connect()->table('room_facilities')
            ->where('facility_id', $id)->countAllResults();
    }

    private function validateInput(array $input, ?int $ignoreId = null): ?string
    {
        $name     = trim($input['name'] ?? '');
        $category = $input['category'] ?? '';

        if ($name === '') {
            return 'Nama fasilitas wajib diisi';
        }
        if (mb_strlen($name) > 100) {
            return 'Nama fasilitas maksimal 100 karakter';
        }
        if (! in_array($category, ['room', 'common'], true)) {
            return 'Kategori harus room atau common';
        }

        $dup = $this->model->where('name', $name)->where('category', $category);
        if ($ignoreId) {
            $dup->where('id !=', $ignoreId);
        }
        if ($dup->countAllResults() > 0) {
            return 'Fasilitas dengan nama ini sudah ada';
        }

        return null;
    }
}