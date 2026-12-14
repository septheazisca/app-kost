<?php

namespace App\Database\Seeds;

use CodeIgniter\Database\Seeder;

// php spark db:seed DemoSeeder

class DemoSeeder extends Seeder
{
    public function run()
    {
        $db = $this->db;

        if ($db->table('rooms')->countAllResults() > 0) {
            echo "Data sudah ada. Import ulang schema_kost.sql untuk mulai dari kosong.\n";
            return;
        }

        $this->placeholder('proofs', 'demo_bukti.png', 'BUKTI TRANSFER (DEMO)');
        $this->placeholder('damages', 'demo_rusak.png', 'FOTO KERUSAKAN (DEMO)');

        $p0 = date('Y-m');
        $p1 = date('Y-m', strtotime('first day of -1 month'));
        $p2 = date('Y-m', strtotime('first day of -2 months'));

        // Pengaturan
        $db->table('settings')->update([
            'kost_name'    => 'Kost Mawar',
            'due_day'      => 5,
            'bank_name'    => 'BCA',
            'bank_account' => '1234567890',
            'bank_holder'  => 'Siti Rahayu',
        ]);

        // Fasilitas
        $facilities = [
            ['AC', 'room'], ['Kasur', 'room'], ['Lemari', 'room'], ['Kamar mandi dalam', 'room'], ['WiFi', 'room'],
            ['Dapur bersama', 'common'], ['Parkir motor', 'common'], ['Ruang tamu', 'common'], ['Mesin cuci', 'common'],
        ];
        $fid = [];
        foreach ($facilities as [$name, $cat]) {
            $db->table('facilities')->insert(['name' => $name, 'category' => $cat]);
            $fid[$name] = $db->insertID();
        }

        // Kamar: nomor => [lantai, harga, fasilitas]
        $roomDefs = [
            '101' => [1, 1200000, ['Kasur', 'Lemari', 'WiFi']],
            '102' => [1, 1200000, ['Kasur', 'Lemari', 'WiFi']],
            '103' => [1, 1300000, ['AC', 'Kasur', 'Lemari', 'WiFi']],
            '201' => [2, 1500000, ['AC', 'Kasur', 'Lemari', 'Kamar mandi dalam', 'WiFi']],
            '202' => [2, 1500000, ['AC', 'Kasur', 'Lemari', 'Kamar mandi dalam', 'WiFi']],
            '203' => [2, 1500000, ['AC', 'Kasur', 'Lemari', 'Kamar mandi dalam', 'WiFi']],
        ];
        $room  = [];
        $price = [];
        foreach ($roomDefs as $number => [$floor, $p, $fac]) {
            $db->table('rooms')->insert(['room_number' => $number, 'floor' => $floor, 'monthly_price' => $p]);
            $rid = $db->insertID();
            $room[$number]  = $rid;
            $price[$number] = $p;
            foreach ($fac as $f) {
                $db->table('room_facilities')->insert(['room_id' => $rid, 'facility_id' => $fid[$f]]);
            }
        }

        $hash = password_hash('demo123', PASSWORD_BCRYPT);

        $addTenant = function (string $name, string $phone, string $roomNo, string $moveIn, bool $active, ?string $moveOut, bool $mustChange) use ($db, $room, $hash): int {
            $db->table('users')->insert([
                'username'             => $phone,
                'password'             => $mustChange ? password_hash($phone, PASSWORD_BCRYPT) : $hash,
                'role'                 => 'tenant',
                'must_change_password' => $mustChange ? 1 : 0,
                'is_active'            => $active ? 1 : 0,
            ]);
            $userId = $db->insertID();
            $db->table('tenants')->insert([
                'user_id'           => $userId,
                'full_name'         => $name,
                'phone'             => $phone,
                'emergency_contact' => 'Keluarga 0812000' . substr($phone, -4),
                'marital_status'    => 'single',
                'room_id'           => $room[$roomNo],
                'move_in_date'      => $moveIn,
                'move_out_date'     => $moveOut,
                'is_active'         => $active ? 1 : 0,
            ]);
            return $db->insertID();
        };

        $addInvoice = function (int $tenantId, string $roomNo, string $period, string $status, ?string $paidAt) use ($db, $room, $price): int {
            $db->table('invoices')->insert([
                'tenant_id' => $tenantId,
                'room_id'   => $room[$roomNo],
                'period'    => $period,
                'amount'    => $price[$roomNo],
                'due_date'  => $period . '-05',
                'status'    => $status,
                'paid_at'   => $paidAt,
            ]);
            return $db->insertID();
        };

        $addPayment = function (int $invoiceId, string $roomNo, string $status, string $createdAt, ?string $reviewedAt) use ($db, $price) {
            $db->table('payments')->insert([
                'invoice_id'  => $invoiceId,
                'amount'      => $price[$roomNo],
                'proof_image' => 'demo_bukti.png',
                'status'      => $status,
                'created_at'  => $createdAt,
                'reviewed_at' => $reviewedAt,
            ]);
        };

        // Penyewa
        $rina  = $addTenant('Rina Marlina',  '081234560001', '101', date('Y-m-01', strtotime('first day of -3 months')), true, null, false);
        $budi  = $addTenant('Budi Santoso',  '081234560002', '102', date('Y-m-01', strtotime('first day of -3 months')), true, null, false);
        $sari  = $addTenant('Sari Wulandari', '081234560003', '201', $p1 . '-01', true, null, false);
        $dewi  = $addTenant('Dewi Anggraini', '081234560004', '202', $p0 . '-01', true, null, true); // login pertama: wajib ganti password
        $andi  = $addTenant('Andi Pratama',  '081234560005', '103', date('Y-m-01', strtotime('first day of -4 months')), false, date('Y-m-t', strtotime($p2 . '-01')), false);

        // Rina: lunas tepat waktu semua
        foreach ([$p2, $p1] as $p) {
            $inv = $addInvoice($rina, '101', $p, 'paid', "$p-03 15:00:00");
            $addPayment($inv, '101', 'approved', "$p-03 09:00:00", "$p-03 15:00:00");
        }
        $inv = $addInvoice($rina, '101', $p0, 'paid', "$p0-01 12:00:00");
        $addPayment($inv, '101', 'approved', "$p0-01 08:00:00", "$p0-01 12:00:00");

        // Budi: bulan lalu telat bayar, bulan ini sedang menunggu verifikasi
        $inv = $addInvoice($budi, '102', $p2, 'paid', "$p2-03 15:00:00");
        $addPayment($inv, '102', 'approved', "$p2-03 09:00:00", "$p2-03 15:00:00");
        $inv = $addInvoice($budi, '102', $p1, 'paid', "$p1-09 15:00:00");
        $addPayment($inv, '102', 'approved', "$p1-09 09:00:00", "$p1-09 15:00:00");
        $inv = $addInvoice($budi, '102', $p0, 'pending', null);
        $addPayment($inv, '102', 'pending', date('Y-m-d H:i:s', strtotime('-1 hour')), null);

        // Sari: menunggak bulan lalu dan bulan ini
        $addInvoice($sari, '201', $p1, 'unpaid', null);
        $addInvoice($sari, '201', $p0, 'unpaid', null);

        // Dewi: belum punya tagihan (dipakai untuk demo "Buat Tagihan")

        // Andi: sudah checkout, masih punya riwayat
        $inv = $addInvoice($andi, '103', $p2, 'paid', "$p2-03 15:00:00");
        $addPayment($inv, '103', 'approved', "$p2-03 09:00:00", "$p2-03 15:00:00");

        // Laporan kerusakan
        $addDamage = function (int $tenantId, string $roomNo, string $title, string $desc, string $status, ?string $note, string $createdAt) use ($db, $room): int {
            $db->table('damage_reports')->insert([
                'tenant_id'   => $tenantId,
                'room_id'     => $room[$roomNo],
                'title'       => $title,
                'description' => $desc,
                'photo'       => 'demo_rusak.png',
                'status'      => $status,
                'owner_note'  => $note,
                'created_at'  => $createdAt,
            ]);
            return $db->insertID();
        };

        $addDamage($budi, '102', 'Keran wastafel bocor', 'Air menetes terus dari sambungan keran.', 'in_progress', 'Tukang dijadwalkan besok pagi', date('Y-m-d H:i:s', strtotime('-5 days')));
        $addDamage($rina, '101', 'Lampu kamar mati', 'Lampu utama kamar tidak menyala sejak semalam.', 'submitted', null, date('Y-m-d H:i:s', strtotime('-1 day')));
        $acReport = $addDamage($sari, '201', 'AC kurang dingin', 'AC menyala tapi udara tidak dingin.', 'done', 'Sudah diservis', date('Y-m-d H:i:s', strtotime('-21 days')));

        // Pengeluaran
        $expenses = [
            ['Token listrik', 'listrik', 480000, "$p0-01", null],
            ['Tagihan air', 'air', 120000, "$p0-01", null],
            ['Kebersihan bulanan', 'kebersihan', 150000, "$p1-15", null],
            ['Perbaikan: AC kurang dingin', 'perbaikan', 250000, "$p1-20", $acReport],
        ];
        foreach ($expenses as [$title, $cat, $amount, $date, $reportId]) {
            $db->table('expenses')->insert([
                'title'            => $title,
                'category'         => $cat,
                'amount'           => $amount,
                'expense_date'     => $date,
                'damage_report_id' => $reportId,
            ]);
        }

        // Rating (Rina bulan ini sengaja belum, untuk demo)
        $db->table('ratings')->insert(['tenant_id' => $rina, 'period' => $p1, 'score' => 5, 'comment' => 'Nyaman dan bersih']);
        $db->table('ratings')->insert(['tenant_id' => $budi, 'period' => $p1, 'score' => 4, 'comment' => 'WiFi kadang lambat']);

        echo "Data demo siap.\n";
        echo "Owner : owner / owner123\n";
        echo "Penyewa (password demo123): 081234560001 Rina, 081234560002 Budi, 081234560003 Sari\n";
        echo "Penyewa baru (wajib ganti password, password awal = nomor): 081234560004 Dewi\n";
    }

    private function placeholder(string $subdir, string $file, string $label): void
    {
        $dir = WRITEPATH . 'uploads/' . $subdir;
        if (! is_dir($dir)) {
            mkdir($dir, 0775, true);
        }

        if (function_exists('imagecreatetruecolor')) {
            $img = imagecreatetruecolor(400, 300);
            imagefilledrectangle($img, 0, 0, 400, 300, imagecolorallocate($img, 230, 238, 245));
            imagestring($img, 5, 90, 140, $label, imagecolorallocate($img, 40, 60, 90));
            imagepng($img, $dir . '/' . $file);
            imagedestroy($img);
            return;
        }

        // Tanpa ekstensi GD: gambar 1x1 piksel sebagai pengganti
        file_put_contents(
            $dir . '/' . $file,
            base64_decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==')
        );
    }
}