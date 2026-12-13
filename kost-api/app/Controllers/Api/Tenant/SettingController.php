<?php

namespace App\Controllers\Api\Tenant;

use App\Controllers\BaseController;
use App\Models\SettingModel;

class SettingController extends BaseController
{
    public function bank()
    {
        $s = (new SettingModel())->getSettings();

        return api_ok([
            'kost_name'    => $s['kost_name'],
            'due_day'      => $s['due_day'],
            'bank_name'    => $s['bank_name'],
            'bank_account' => $s['bank_account'],
            'bank_holder'  => $s['bank_holder'],
        ]);
    }
}