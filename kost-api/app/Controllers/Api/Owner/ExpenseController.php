<?php

namespace App\Controllers\Api\Owner;

use App\Controllers\BaseController;
use App\Models\ExpenseModel;

class ExpenseController extends BaseController
{
    private const CATEGORIES = ['listrik', 'air', 'perbaikan', 'kebersihan', 'lainnya'];

    private ExpenseModel $model;

    public function __construct()
    {
        $this->model = new ExpenseModel();
    }

    public function index()
    {
        $month = (string) $this->request->getGet('month');
        $q     = $this->model;

        if (preg_match('/^\d{4}-(0[1-9]|1[0-2])$/', $month)) {
            $q = $q->where('expense_date >=', $month . '-01')
                   ->where('expense_date <=', date('Y-m-t', strtotime($month . '-01')));
        }

        return api_ok($q->orderBy('expense_date', 'DESC')->orderBy('id', 'DESC')->findAll());
    }

    public function create()
    {
        $input = $this->request->getJSON(true) ?? [];
        [$err, $data] = $this->validateInput($input);
        if ($err) {
            return api_error($err, 422);
        }

        $id = $this->model->insert($data);
        return api_ok($this->model->find($id), 'Pengeluaran dicatat', 201);
    }

    public function update(int $id)
    {
        if (! $this->model->find($id)) {
            return api_error('Pengeluaran tidak ditemukan', 404);
        }

        $input = $this->request->getJSON(true) ?? [];
        [$err, $data] = $this->validateInput($input);
        if ($err) {
            return api_error($err, 422);
        }

        $this->model->update($id, $data);
        return api_ok($this->model->find($id), 'Pengeluaran diperbarui');
    }

    public function delete(int $id)
    {
        if (! $this->model->find($id)) {
            return api_error('Pengeluaran tidak ditemukan', 404);
        }

        $this->model->delete($id);
        return api_ok(null, 'Pengeluaran dihapus');
    }

    /** @return array{0: ?string, 1: array} */
    private function validateInput(array $input): array
    {
        $title    = trim((string) ($input['title'] ?? ''));
        $category = (string) ($input['category'] ?? '');
        $amount   = filter_var($input['amount'] ?? null, FILTER_VALIDATE_INT);
        $date     = (string) ($input['expense_date'] ?? '');
        $note     = trim((string) ($input['note'] ?? ''));

        if ($title === '' || mb_strlen($title) > 150) {
            return ['Judul wajib diisi (maksimal 150 karakter)', []];
        }
        if (! in_array($category, self::CATEGORIES, true)) {
            return ['Kategori tidak valid', []];
        }
        if ($amount === false || $amount < 1 || $amount > 1000000000) {
            return ['Nominal harus angka lebih dari 0', []];
        }
        $dt = \DateTime::createFromFormat('Y-m-d', $date);
        if ($dt === false || $dt->format('Y-m-d') !== $date || (int) $dt->format('Y') < 2000) {
            return ['Tanggal tidak valid (format YYYY-MM-DD)', []];
        }
        if (mb_strlen($note) > 1000) {
            return ['Catatan maksimal 1000 karakter', []];
        }

        return [null, [
            'title'        => $title,
            'category'     => $category,
            'amount'       => $amount,
            'expense_date' => $date,
            'note'         => $note === '' ? null : $note,
        ]];
    }
}