<?php

namespace App\Database\Seeds;

use CodeIgniter\Database\Seeder;

class InitialSeeder extends Seeder
{
    public function run()
    {
        $exists = $this->db->table('users')->where('username', 'owner')->countAllResults();
        if ($exists) {
            return;
        }

        $this->db->table('users')->insert([
            'username'             => 'owner',
            'password'             => password_hash('owner123', PASSWORD_BCRYPT),
            'role'                 => 'owner',
            'must_change_password' => 0,
            'is_active'            => 1,
        ]);
    }
}
