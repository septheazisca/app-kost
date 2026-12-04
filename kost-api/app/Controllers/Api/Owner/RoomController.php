<?php

namespace App\Controllers\Api\Owner;

use App\Controllers\BaseController;
use App\Models\RoomModel;

class RoomController extends BaseController
{
    private RoomModel $model;

    public function __construct()
    {
        $this->model = new RoomModel();
    }

    public function index()
    {
        $status = $this->request->getGet('status');
        $status = in_array($status, ['vacant', 'occupied'], true) ? $status : null;

        return api_ok($this->model->listWithStatus($status));
    }

    public function vacant()
    {
        return api_ok($this->model->listWithStatus('vacant'));
    }

    public function show(int $id)
    {
        $room = $this->model->findDetail($id);
        if (! $room) {
            return api_error('Kamar tidak ditemukan', 404);
        }
        return api_ok($room);
    }

    public function create()
    {
        $input = $this->request->getJSON(true) ?? [];
        [$err, $data, $facilityIds] = $this->validateInput($input);
        if ($err) {
            return api_error($err, 422);
        }

        $db = db_connect();
        $db->transStart();
        $id = $this->model->insert($data);
        $this->model->syncFacilities($id, $facilityIds);
        $db->transComplete();

        if (! $db->transStatus()) {
            return api_error('Gagal menyimpan kamar', 500);
        }
        return api_ok($this->model->findDetail($id), 'Kamar ditambahkan', 201);
    }

    public function update(int $id)
    {
        if (! $this->model->find($id)) {
            return api_error('Kamar tidak ditemukan', 404);
        }

        $input = $this->request->getJSON(true) ?? [];
        [$err, $data, $facilityIds] = $this->validateInput($input, $id);
        if ($err) {
            return api_error($err, 422);
        }

        $db = db_connect();
        $db->transStart();
        $this->model->update($id, $data);
        $this->model->syncFacilities($id, $facilityIds);
        $db->transComplete();

        if (! $db->transStatus()) {
            return api_error('Gagal memperbarui kamar', 500);
        }
        return api_ok($this->model->findDetail($id), 'Kamar diperbarui');
    }

    public function delete(int $id)
    {
        $room = $this->model->findDetail($id);
        if (! $room) {
            return api_error('Kamar tidak ditemukan', 404);
        }
        if ($room['status'] === 'occupied') {
            return api_error('Kamar masih ditempati, tidak bisa dihapus', 409);
        }

        $history = db_connect()->table('tenants')->where('room_id', $id)->countAllResults();
        if ($history > 0) {
            return api_error('Kamar punya riwayat penyewa, tidak bisa dihapus', 409);
        }

        $this->model->delete($id); // room_facilities ikut terhapus (CASCADE)
        return api_ok(null, 'Kamar dihapus');
    }

    /** @return array{0: ?string, 1: array, 2: array} [pesan error, data kamar, id fasilitas] */
    private function validateInput(array $input, ?int $ignoreId = null): array
    {
        $number = trim((string) ($input['room_number'] ?? ''));
        $floor  = filter_var($input['floor'] ?? 1, FILTER_VALIDATE_INT);
        $price  = filter_var($input['monthly_price'] ?? null, FILTER_VALIDATE_INT);
        $note   = trim((string) ($input['note'] ?? ''));

        if ($number === '') {
            return ['Nomor kamar wajib diisi', [], []];
        }
        if (mb_strlen($number) > 20) {
            return ['Nomor kamar maksimal 20 karakter', [], []];
        }
        if ($floor === false || $floor < 1 || $floor > 99) {
            return ['Lantai harus angka 1-99', [], []];
        }
        if ($price === false || $price < 1 || $price > 100000000) {
            return ['Harga sewa harus angka lebih dari 0', [], []];
        }

        $dup = db_connect()->table('rooms')->where('room_number', $number);
        if ($ignoreId) {
            $dup->where('id !=', $ignoreId);
        }
        if ($dup->countAllResults() > 0) {
            return ['Nomor kamar sudah dipakai', [], []];
        }

        $ids = array_values(array_unique(array_map('intval', (array) ($input['facility_ids'] ?? []))));
        if ($ids) {
            $valid = db_connect()->table('facilities')
                ->whereIn('id', $ids)->where('category', 'room')->countAllResults();
            if ($valid !== count($ids)) {
                return ['Fasilitas tidak valid, hanya fasilitas kategori kamar yang boleh dipilih', [], []];
            }
        }

        return [null, [
            'room_number'   => $number,
            'floor'         => $floor,
            'monthly_price' => $price,
            'note'          => $note === '' ? null : $note,
        ], $ids];
    }
}