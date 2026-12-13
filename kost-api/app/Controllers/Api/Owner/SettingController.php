<?php

namespace App\Controllers\Api\Owner;

use App\Controllers\BaseController;
use App\Models\SettingModel;

class SettingController extends BaseController
{
    public function show()
    {
        return api_ok((new SettingModel())->getSettings());
    }

    public function update()
    {
        $input   = $this->request->getJSON(true) ?? [];
        $name    = trim((string) ($input['kost_name'] ?? ''));
        $dueDay  = filter_var($input['due_day'] ?? null, FILTER_VALIDATE_INT);
        $bank    = trim((string) ($input['bank_name'] ?? ''));
        $account = trim((string) ($input['bank_account'] ?? ''));
        $holder  = trim((string) ($input['bank_holder'] ?? ''));

        if ($name === '' || mb_strlen($name) > 100) {
            return api_error('Nama kost wajib diisi (maksimal 100 karakter)', 422);
        }
        if ($dueDay === false || $dueDay < 1 || $dueDay > 28) {
            return api_error('Tanggal jatuh tempo harus 1-28', 422);
        }
        if (mb_strlen($bank) > 50 || mb_strlen($account) > 50 || mb_strlen($holder) > 100) {
            return api_error('Data rekening terlalu panjang', 422);
        }

        $model   = new SettingModel();
        $current = $model->getSettings();
        $model->update($current['id'], [
            'kost_name'    => $name,
            'due_day'      => $dueDay,
            'bank_name'    => $bank === '' ? null : $bank,
            'bank_account' => $account === '' ? null : $account,
            'bank_holder'  => $holder === '' ? null : $holder,
        ]);

        return api_ok($model->find($current['id']), 'Pengaturan disimpan');
    }
}