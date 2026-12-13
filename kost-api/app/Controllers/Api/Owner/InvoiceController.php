<?php

namespace App\Controllers\Api\Owner;

use App\Controllers\BaseController;
use App\Libraries\InvoiceGenerator;
use App\Models\InvoiceModel;

class InvoiceController extends BaseController
{
    private InvoiceModel $model;

    public function __construct()
    {
        $this->model = new InvoiceModel();
    }

    public function index()
    {
        $period = (string) $this->request->getGet('period');
        $period = preg_match('/^\d{4}-(0[1-9]|1[0-2])$/', $period) ? $period : null;

        $status = (string) $this->request->getGet('status');
        $status = in_array($status, ['unpaid', 'pending', 'paid', 'late'], true) ? $status : null;

        return api_ok($this->model->listForOwner($period, $status));
    }

    public function show(int $id)
    {
        $invoice = $this->model->findDetail($id);
        if (! $invoice) {
            return api_error('Tagihan tidak ditemukan', 404);
        }
        return api_ok($invoice);
    }

    public function generate()
    {
        $input  = $this->request->getJSON(true) ?? [];
        $period = (string) ($input['period'] ?? date('Y-m'));

        try {
            $result = (new InvoiceGenerator())->generate($period);
        } catch (\InvalidArgumentException $e) {
            return api_error($e->getMessage(), 422);
        }

        return api_ok(
            $result,
            "{$result['created']} tagihan dibuat, {$result['skipped']} sudah ada"
        );
    }
}