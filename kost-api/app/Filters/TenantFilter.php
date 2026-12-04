<?php

namespace App\Filters;

use App\Libraries\AuthUser;
use CodeIgniter\Filters\FilterInterface;
use CodeIgniter\HTTP\RequestInterface;
use CodeIgniter\HTTP\ResponseInterface;

class TenantFilter implements FilterInterface
{
    public function before(RequestInterface $request, $arguments = null)
    {
        helper('api');

        $user = AuthUser::get();
        if (! $user || $user['role'] !== 'tenant') {
            return api_error('Akses ditolak', 403);
        }
    }

    public function after(RequestInterface $request, ResponseInterface $response, $arguments = null)
    {
    }
}