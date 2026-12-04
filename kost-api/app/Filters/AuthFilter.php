<?php

namespace App\Filters;

use App\Libraries\AuthUser;
use CodeIgniter\Filters\FilterInterface;
use CodeIgniter\HTTP\RequestInterface;
use CodeIgniter\HTTP\ResponseInterface;
use Firebase\JWT\JWT;
use Firebase\JWT\Key;

class AuthFilter implements FilterInterface
{
    public function before(RequestInterface $request, $arguments = null)
    {
        helper('api');
        helper('url');

        $header = $request->getHeaderLine('Authorization');
        if (! preg_match('/^Bearer\s+(.+)$/i', $header, $m)) {
            return api_error('Token tidak ditemukan', 401);
        }

        try {
            $decoded = JWT::decode($m[1], new Key(env('JWT_SECRET'), 'HS256'));
        } catch (\Throwable $e) {
            return api_error('Token tidak valid atau kedaluwarsa', 401);
        }

        // Cek ke database tiap request, supaya akun yang dinonaktifkan langsung tertolak
        $user = db_connect()->table('users')
            ->select('id, username, role, is_active, must_change_password')
            ->where('id', (int) $decoded->sub)
            ->get()->getRowArray();

        if (! $user || ! $user['is_active']) {
            return api_error('Akun tidak aktif', 401);
        }

        if ($user['must_change_password']) {
            $path = trim(uri_string(), '/');
            if (! in_array($path, ['api/auth/change-password', 'api/auth/me'], true)) {
                return api_error('Wajib mengganti password terlebih dahulu', 403, ['must_change_password' => true]);
            }
        }

        AuthUser::set($user);
    }

    public function after(RequestInterface $request, ResponseInterface $response, $arguments = null)
    {
        helper('url');
    }
}