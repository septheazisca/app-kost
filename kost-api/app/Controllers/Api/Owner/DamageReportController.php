<?php

namespace App\Controllers\Api\Owner;

use App\Controllers\BaseController;
use App\Models\DamageReportModel;
use App\Models\ExpenseModel;

class DamageReportController extends BaseController
{
    private DamageReportModel $model;

    public function __construct()
    {
        $this->model = new DamageReportModel();
    }

    public function index()
    {
        $status = (string) $this->request->getGet('status');
        return api_ok($this->model->listForOwner($status === '' ? null : $status));
    }

    public function show(int $id)
    {
        $report = $this->model->findForOwner($id);
        if (! $report) {
            return api_error('Laporan tidak ditemukan', 404);
        }
        return api_ok($report);
    }

    public function photo(int $id)
    {
        $report = $this->model->find($id);
        if (! $report) {
            return api_error('Laporan tidak ditemukan', 404);
        }
        return api_image_file('damages', $report['photo']);
    }

    public function updateStatus(int $id)
    {
        $report = $this->model->findForOwner($id);
        if (! $report) {
            return api_error('Laporan tidak ditemukan', 404);
        }

        $input  = $this->request->getJSON(true) ?? [];
        $status = (string) ($input['status'] ?? '');
        $note   = trim((string) ($input['owner_note'] ?? ''));

        if (! in_array($status, DamageReportModel::STATUSES, true)) {
            return api_error('Status tidak valid', 422);
        }
        if ($status === 'rejected' && $note === '') {
            return api_error('Catatan wajib diisi bila laporan ditolak', 422);
        }
        if (mb_strlen($note) > 1000) {
            return api_error('Catatan maksimal 1000 karakter', 422);
        }
        if ($status === 'rejected' && $report['expense_id']) {
            return api_error('Laporan ini sudah punya pengeluaran. Hapus pengeluarannya dulu sebelum menolak', 409);
        }

        $this->model->update($id, [
            'status'     => $status,
            'owner_note' => $note === '' ? null : $note,
        ]);

        return api_ok($this->model->findForOwner($id), 'Status laporan diperbarui');
    }

    public function toExpense(int $id)
    {
        $report = $this->model->findForOwner($id);
        if (! $report) {
            return api_error('Laporan tidak ditemukan', 404);
        }
        if ($report['status'] === 'rejected') {
            return api_error('Laporan yang ditolak tidak bisa dijadikan pengeluaran', 409);
        }
        if ($report['expense_id']) {
            return api_error('Laporan ini sudah dicatat sebagai pengeluaran', 409);
        }

        $expenses = new ExpenseModel();
        [$err, $data] = $expenses->validateInput($this->request->getJSON(true) ?? []);
        if ($err) {
            return api_error($err, 422);
        }
        $data['damage_report_id'] = $id;

        $db = db_connect();
        try {
            $db->transException(true)->transStart();

            // Kunci baris laporan: dua klik bersamaan tidak bisa membuat pengeluaran ganda
            $db->query('SELECT id FROM damage_reports WHERE id = ? FOR UPDATE', [$id]);
            if ($db->table('expenses')->where('damage_report_id', $id)->countAllResults() > 0) {
                throw new \DomainException('duplikat');
            }

            $expenseId = $expenses->insert($data);
            $db->transComplete();
        } catch (\DomainException $e) {
            $db->transRollback();
            return api_error('Laporan ini sudah dicatat sebagai pengeluaran', 409);
        } catch (\Throwable $e) {
            $db->transRollback();
            log_message('error', $e->getMessage());
            return api_error('Gagal mencatat pengeluaran', 500);
        }

        return api_ok($expenses->find($expenseId), 'Pengeluaran dicatat dari laporan kerusakan', 201);
    }
}