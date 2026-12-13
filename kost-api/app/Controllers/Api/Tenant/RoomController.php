<?php

namespace App\Controllers\Api\Tenant;

use App\Controllers\BaseController;
use App\Models\RoomModel;

class RoomController extends BaseController
{
    public function vacant()
    {
        return api_ok((new RoomModel())->vacantWithFacilities());
    }
}