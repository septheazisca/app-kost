<?php

namespace App\Controllers\Api\Owner;

use App\Controllers\BaseController;
use App\Models\RatingModel;

class RatingController extends BaseController
{
    public function index()
    {
        $model = new RatingModel();

        return api_ok($model->stats() + [
            'ratings' => $model->listForOwner(),
        ]);
    }
}