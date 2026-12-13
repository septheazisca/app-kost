<?php

namespace App\Controllers\Api\Tenant;

use App\Controllers\BaseController;
use App\Libraries\AuthUser;
use App\Models\TenantModel;

class ProfileController extends BaseController
{
    public function show()
    {
        // tenant dicari dari user di token, bukan dari input request
        $tenant = (new TenantModel())->findByUserId((int) AuthUser::get()['id']);
        if (! $tenant) {
            return api_error('Data penyewa tidak ditemukan', 404);
        }
        unset($tenant['user_id']);
        return api_ok($tenant);
    }
}