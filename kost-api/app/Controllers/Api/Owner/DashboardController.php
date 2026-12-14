<?php

namespace App\Controllers\Api\Owner;

use App\Controllers\BaseController;
use App\Models\RoomModel;

class DashboardController extends BaseController
{
    public function summary()
    {
        $db        = db_connect();
        $thisMonth = date('Y-m');
        $lastMonth = date('Y-m', strtotime('first day of last month'));

        $incomeNow     = $this->income($thisMonth);
        $incomeBefore  = $this->income($lastMonth);
        $expenseNow    = $this->expense($thisMonth);
        $expenseBefore = $this->expense($lastMonth);

        $roomsTotal    = $db->table('rooms')->countAllResults();
        $roomsOccupied = $db->table('tenants')->where('is_active', 1)->countAllResults();

        return api_ok([
            'month'                => $thisMonth,
            'income_this_month'    => $incomeNow,
            'income_last_month'    => $incomeBefore,
            'expense_this_month'   => $expenseNow,
            'expense_last_month'   => $expenseBefore,
            'net_this_month'       => $incomeNow - $expenseNow,
            'pending_payments'     => $db->table('payments')->where('status', 'pending')->countAllResults(),
            'late_invoices'        => $db->table('invoices')->where('status', 'unpaid')
                                         ->where('due_date <', date('Y-m-d'))->countAllResults(),
            'rooms_total'          => $roomsTotal,
            'rooms_occupied'       => $roomsOccupied,
            'rooms_vacant'         => max(0, $roomsTotal - $roomsOccupied),
        ]);
    }

    public function finance()
    {
        $month = $this->monthParam();
        [$start, $next] = $this->incomeRange($month);
        $db = db_connect();

        $incomes = $db->table('payments p')
            ->select('p.id, p.amount, i.period, i.paid_at, t.full_name AS tenant_name, r.room_number')
            ->join('invoices i', 'i.id = p.invoice_id')
            ->join('tenants t', 't.id = i.tenant_id')
            ->join('rooms r', 'r.id = i.room_id')
            ->where('p.status', 'approved')
            ->where('i.paid_at >=', $start)
            ->where('i.paid_at <', $next)
            ->orderBy('i.paid_at', 'DESC')
            ->get()->getResultArray();

        $expenses = $db->table('expenses')
            ->select('id, title, category, amount, expense_date')
            ->where('expense_date >=', $month . '-01')
            ->where('expense_date <=', date('Y-m-t', strtotime($month . '-01')))
            ->orderBy('expense_date', 'DESC')
            ->orderBy('id', 'DESC')
            ->get()->getResultArray();

        $incomeTotal  = (int) array_sum(array_column($incomes, 'amount'));
        $expenseTotal = (int) array_sum(array_column($expenses, 'amount'));

        return api_ok([
            'month'         => $month,
            'income_total'  => $incomeTotal,
            'expense_total' => $expenseTotal,
            'net'           => $incomeTotal - $expenseTotal,
            'incomes'       => $incomes,
            'expenses'      => $expenses,
        ]);
    }

    public function occupancy()
    {
        $rooms    = (new RoomModel())->listWithStatus();
        $occupied = count(array_filter($rooms, fn ($r) => $r['status'] === 'occupied'));

        return api_ok([
            'total'    => count($rooms),
            'occupied' => $occupied,
            'vacant'   => count($rooms) - $occupied,
            'rooms'    => $rooms,
        ]);
    }

    public function punctuality()
    {
        $sql = "SELECT t.id, t.full_name, t.is_active, r.room_number,
                    COALESCE(SUM(i.status = 'paid' AND DATE(p.created_at) <= i.due_date), 0) AS on_time,
                    COALESCE(SUM(i.status = 'paid' AND DATE(p.created_at) >  i.due_date), 0) AS late,
                    COALESCE(SUM(i.status = 'unpaid' AND i.due_date < ?), 0) AS overdue
                FROM tenants t
                JOIN rooms r ON r.id = t.room_id
                LEFT JOIN invoices i ON i.tenant_id = t.id
                LEFT JOIN payments p ON p.invoice_id = i.id AND p.status = 'approved'
                GROUP BY t.id, t.full_name, t.is_active, r.room_number
                HAVING t.is_active = 1 OR (on_time + late + overdue) > 0
                ORDER BY overdue DESC, late DESC, t.full_name ASC";

        $rows = db_connect()->query($sql, [date('Y-m-d')])->getResultArray();
        return api_ok($rows);
    }

    // ---------- helper ----------

    private function monthParam(): string
    {
        $month = (string) $this->request->getGet('month');
        return preg_match('/^\d{4}-(0[1-9]|1[0-2])$/', $month) ? $month : date('Y-m');
    }

    /** @return array{0: string, 1: string} [awal bulan, awal bulan berikutnya] */
    private function incomeRange(string $month): array
    {
        return [
            $month . '-01 00:00:00',
            date('Y-m-d 00:00:00', strtotime($month . '-01 +1 month')),
        ];
    }

    private function income(string $month): int
    {
        [$start, $next] = $this->incomeRange($month);

        $row = db_connect()->table('payments p')
            ->selectSum('p.amount', 'total')
            ->join('invoices i', 'i.id = p.invoice_id')
            ->where('p.status', 'approved')
            ->where('i.paid_at >=', $start)
            ->where('i.paid_at <', $next)
            ->get()->getRowArray();

        return (int) ($row['total'] ?? 0);
    }

    private function expense(string $month): int
    {
        $row = db_connect()->table('expenses')
            ->selectSum('amount', 'total')
            ->where('expense_date >=', $month . '-01')
            ->where('expense_date <=', date('Y-m-t', strtotime($month . '-01')))
            ->get()->getRowArray();

        return (int) ($row['total'] ?? 0);
    }
}