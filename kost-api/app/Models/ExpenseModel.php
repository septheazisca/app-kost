<?php

namespace App\Models;

use CodeIgniter\Model;

class ExpenseModel extends Model
{
    public const CATEGORIES = ['listrik', 'air', 'perbaikan', 'kebersihan', 'lainnya'];

    protected $table         = 'expenses';
    protected $primaryKey    = 'id';
    protected $returnType    = 'array';
    protected $allowedFields = ['title', 'category', 'amount', 'expense_date', 'note', 'damage_report_id'];

    /** @return array{0: ?string, 1: array} [pesan error, data siap simpan] */
    public function validateInput(array $input): array
    {
        $title    = trim((string) ($input['title'] ?? ''));
        $category = (string) ($input['category'] ?? '');
        $amount   = filter_var($input['amount'] ?? null, FILTER_VALIDATE_INT);
        $date     = (string) ($input['expense_date'] ?? '');
        $note     = trim((string) ($input['note'] ?? ''));

        if ($title === '' || mb_strlen($title) > 150) {
            return ['Judul wajib diisi (maksimal 150 karakter)', []];
        }
        if (! in_array($category, self::CATEGORIES, true)) {
            return ['Kategori tidak valid', []];
        }
        if ($amount === false || $amount < 1 || $amount > 1000000000) {
            return ['Nominal harus angka lebih dari 0', []];
        }
        $dt = \DateTime::createFromFormat('Y-m-d', $date);
        if ($dt === false || $dt->format('Y-m-d') !== $date || (int) $dt->format('Y') < 2000) {
            return ['Tanggal tidak valid (format YYYY-MM-DD)', []];
        }
        if (mb_strlen($note) > 1000) {
            return ['Catatan maksimal 1000 karakter', []];
        }

        return [null, [
            'title'        => $title,
            'category'     => $category,
            'amount'       => $amount,
            'expense_date' => $date,
            'note'         => $note === '' ? null : $note,
        ]];
    }
}