<?php

namespace App\Controllers\Api\Owner;

use App\Controllers\BaseController;
use App\Models\PaymentModel;

class PaymentController extends BaseController
{
    private PaymentModel $model;

    public function __construct()
    {
        $this->model = new PaymentModel();
    }

    public function index()
    {
        $status = (string) $this->request->getGet('status');
        return api_ok($this->model->listForOwner($status === '' ? null : $status));
    }

    public function show(int $id)
    {
        $payment = $this->model->findForOwner($id);
        if (! $payment) {
            return api_error('Pembayaran tidak ditemukan', 404);
        }
        return api_ok($payment);
    }

    public function approve(int $id)
    {
        $payment = $this->model->find($id);
        if (! $payment) {
            return api_error('Pembayaran tidak ditemukan', 404);
        }
        if ($payment['status'] !== 'pending') {
            return api_error('Pembayaran ini sudah diproses', 409);
        }

        $db  = db_connect();
        $now = date('Y-m-d H:i:s');
        try {
            $db->transException(true)->transStart();

            // Syarat status di WHERE: hanya satu proses yang bisa berhasil
            $db->table('payments')->where('id', $id)->where('status', 'pending')
                ->update(['status' => 'approved', 'reviewed_at' => $now]);
            if ($db->affectedRows() !== 1) {
                throw new \RuntimeException('Pembayaran sudah diproses');
            }

            $db->table('invoices')->where('id', $payment['invoice_id'])->where('status', 'pending')
                ->update(['status' => 'paid', 'paid_at' => $now]);
            if ($db->affectedRows() !== 1) {
                throw new \RuntimeException('Status tagihan tidak sesuai');
            }

            $db->transComplete();
        } catch (\Throwable $e) {
            $db->transRollback();
            log_message('error', $e->getMessage());
            return api_error('Gagal memproses, mungkin sudah diproses sebelumnya. Muat ulang daftar', 409);
        }

        return api_ok($this->model->findForOwner($id), 'Pembayaran diterima, tagihan lunas');
    }

    public function reject(int $id)
    {
        $payment = $this->model->find($id);
        if (! $payment) {
            return api_error('Pembayaran tidak ditemukan', 404);
        }
        if ($payment['status'] !== 'pending') {
            return api_error('Pembayaran ini sudah diproses', 409);
        }

        $input  = $this->request->getJSON(true) ?? [];
        $reason = trim((string) ($input['reason'] ?? ''));
        if ($reason === '') {
            return api_error('Alasan penolakan wajib diisi', 422);
        }
        if (mb_strlen($reason) > 255) {
            return api_error('Alasan maksimal 255 karakter', 422);
        }

        $db  = db_connect();
        $now = date('Y-m-d H:i:s');
        try {
            $db->transException(true)->transStart();

            $db->table('payments')->where('id', $id)->where('status', 'pending')
                ->update(['status' => 'rejected', 'reject_reason' => $reason, 'reviewed_at' => $now]);
            if ($db->affectedRows() !== 1) {
                throw new \RuntimeException('Pembayaran sudah diproses');
            }

            // Tagihan kembali unpaid supaya penyewa bisa upload ulang
            $db->table('invoices')->where('id', $payment['invoice_id'])->where('status', 'pending')
                ->update(['status' => 'unpaid']);
            if ($db->affectedRows() !== 1) {
                throw new \RuntimeException('Status tagihan tidak sesuai');
            }

            $db->transComplete();
        } catch (\Throwable $e) {
            $db->transRollback();
            log_message('error', $e->getMessage());
            return api_error('Gagal memproses, mungkin sudah diproses sebelumnya. Muat ulang daftar', 409);
        }

        return api_ok($this->model->findForOwner($id), 'Pembayaran ditolak, penyewa bisa upload ulang');
    }

    public function proof(int $id)
    {
        $payment = $this->model->find($id);
        if (! $payment) {
            return api_error('Pembayaran tidak ditemukan', 404);
        }
        return api_proof_file($payment['proof_image']);
    }
}