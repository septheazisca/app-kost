<?php

namespace App\Commands;

use App\Libraries\InvoiceGenerator;
use CodeIgniter\CLI\BaseCommand;
use CodeIgniter\CLI\CLI;

class GenerateInvoices extends BaseCommand
{
    protected $group       = 'Kost';
    protected $name        = 'invoices:generate';
    protected $description = 'Membuat tagihan bulanan untuk semua penyewa aktif.';
    protected $usage       = 'invoices:generate [YYYY-MM]';
    protected $arguments   = ['YYYY-MM' => 'Periode (opsional, default bulan ini)'];

    public function run(array $params)
    {
        $period = $params[0] ?? date('Y-m');

        try {
            $r = (new InvoiceGenerator())->generate($period);
        } catch (\InvalidArgumentException $e) {
            CLI::error($e->getMessage());
            return;
        }

        CLI::write("Periode {$r['period']}: {$r['created']} tagihan dibuat, {$r['skipped']} sudah ada.", 'green');
    }
}