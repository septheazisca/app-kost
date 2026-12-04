<?php

namespace App\Controllers\Api;

use App\Controllers\BaseController;

class PingController extends BaseController
{
    public function owner()
    {
        return api_ok(null, 'Halo owner');
    }

    public function tenant()
    {
        return api_ok(null, 'Halo tenant');
    }
}