<?php

namespace App\Models;

use CodeIgniter\Model;

class SettingModel extends Model
{
    protected $table         = 'settings';
    protected $primaryKey    = 'id';
    protected $returnType    = 'array';
    protected $allowedFields = ['kost_name', 'due_day', 'bank_name', 'bank_account', 'bank_holder'];

    /** Selalu ada satu baris pengaturan. */
    public function getSettings(): array
    {
        $row = $this->orderBy('id', 'ASC')->first();
        if (! $row) {
            $id  = $this->insert(['kost_name' => 'Kost Saya', 'due_day' => 5]);
            $row = $this->find($id);
        }
        return $row;
    }
}