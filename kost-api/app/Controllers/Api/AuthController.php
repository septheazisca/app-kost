<?php

namespace App\Controllers\Api;

use App\Controllers\BaseController;
use App\Libraries\AuthUser;
use Firebase\JWT\JWT;

class AuthController extends BaseController
{
    public function login()
    {
        $input    = $this->request->getJSON(true) ?? [];
        $username = trim($input['username'] ?? '');
        $password = $input['password'] ?? '';

        if ($username === '' || $password === '') {
            return api_error('Username dan password wajib diisi', 422);
        }

        $user = db_connect()->table('users')
            ->where('username', $username)
            ->get()->getRowArray();

        if (! $user || ! password_verify($password, $user['password'])) {
            return api_error('Username atau password salah', 401);
        }
        if (! $user['is_active']) {
            return api_error('Akun tidak aktif', 403);
        }

        $now   = time();
        $token = JWT::encode([
            'iat'  => $now,
            'exp'  => $now + 60 * 60 * 24 * 7, // berlaku 7 hari
            'sub'  => (int) $user['id'],
            'role' => $user['role'],
        ], env('JWT_SECRET'), 'HS256');

        return api_ok([
            'token'                => $token,
            'role'                 => $user['role'],
            'must_change_password' => (bool) $user['must_change_password'],
        ], 'Login berhasil');
    }

    public function me()
    {
        return api_ok(AuthUser::get());
    }

    public function changePassword()
    {
        $input = $this->request->getJSON(true) ?? [];
        $old   = $input['old_password'] ?? '';
        $new   = $input['new_password'] ?? '';

        if ($old === '' || $new === '') {
            return api_error('Password lama dan baru wajib diisi', 422);
        }
        if (strlen($new) < 6) {
            return api_error('Password baru minimal 6 karakter', 422);
        }
        if ($old === $new) {
            return api_error('Password baru harus berbeda dari password lama', 422);
        }

        $current = AuthUser::get();
        $db      = db_connect();
        $row     = $db->table('users')->select('password')
                    ->where('id', $current['id'])->get()->getRowArray();

        if (! password_verify($old, $row['password'])) {
            return api_error('Password lama salah', 422);
        }

        $db->table('users')->where('id', $current['id'])->update([
            'password'             => password_hash($new, PASSWORD_BCRYPT),
            'must_change_password' => 0,
        ]);

        return api_ok(null, 'Password berhasil diganti');
    }
}