<?php

namespace App\Controllers\Api\Owner;

use App\Controllers\BaseController;
use App\Models\ExpenseModel;

class ExpenseController extends BaseController
{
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
        [$err, $data] = $this->model->validateInput($input);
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
        [$err, $data] = $this->model->validateInput($input);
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
}