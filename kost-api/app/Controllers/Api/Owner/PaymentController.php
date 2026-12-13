<?php

namespace App\Controllers\Api\Owner;

use App\Controllers\BaseController;
use App\Models\PaymentModel;

class PaymentController extends BaseController
{
    public function proof(int $id)
    {
        $payment = (new PaymentModel())->find($id);
        if (! $payment) {
            return api_error('Pembayaran tidak ditemukan', 404);
        }
        return api_proof_file($payment['proof_image']);
    }
}