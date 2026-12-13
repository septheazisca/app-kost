<?php

namespace App\Libraries;

use App\Models\SettingModel;

class InvoiceGenerator
{
    /**
     * Satu tagihan per penyewa aktif untuk periode YYYY-MM. Aman dijalankan berulang.
     *
     * @return array{period: string, due_date: string, created: int, skipped: int}
     */
    public function generate(string $period): array
    {
        if (! preg_match('/^\d{4}-(0[1-9]|1[0-2])$/', $period)) {
            throw new \InvalidArgumentException('Format periode harus YYYY-MM');
        }
        if ($period > date('Y-m', strtotime('first day of next month'))) {
            throw new \InvalidArgumentException('Periode maksimal bulan depan');
        }

        $db      = db_connect();
        $dueDay  = max(1, min(28, (int) (new SettingModel())->getSettings()['due_day']));
        $dueDate = sprintf('%s-%02d', $period, $dueDay);
        $lastDay = date('Y-m-t', strtotime($period . '-01'));

        // Penyewa aktif yang sudah masuk paling lambat di akhir periode itu
        $tenants = $db->table('tenants t')
            ->select('t.id, t.room_id, r.monthly_price')
            ->join('rooms r', 'r.id = t.room_id')
            ->where('t.is_active', 1)
            ->where('t.move_in_date <=', $lastDay)
            ->get()->getResultArray();

        $existing = array_column(
            $db->table('invoices')->select('tenant_id')->where('period', $period)->get()->getResultArray(),
            'tenant_id'
        );

        $rows = [];
        foreach ($tenants as $t) {
            if (in_array($t['id'], $existing)) {
                continue;
            }
            $rows[] = [
                'tenant_id' => $t['id'],
                'room_id'   => $t['room_id'],
                'period'    => $period,
                'amount'    => $t['monthly_price'], // disalin, supaya riwayat tidak berubah bila harga diubah
                'due_date'  => $dueDate,
                'status'    => 'unpaid',
            ];
        }

        $created = 0;
        if ($rows) {
            // IGNORE = jaring pengaman dari unique key (tenant_id, period)
            $builder = $db->table('invoices')->ignore(true);
            $builder->insertBatch($rows);
            $created = $db->affectedRows();
        }

        return [
            'period'   => $period,
            'due_date' => $dueDate,
            'created'  => $created,
            'skipped'  => count($tenants) - $created,
        ];
    }
}