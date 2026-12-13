import 'package:flutter/material.dart';
import '../core/utils.dart';
import 'invoice.dart';

class InvoiceInfo extends StatelessWidget {
  final Invoice invoice;
  final bool showTenant;
  final void Function(PaymentAttempt)? onViewProof;

  const InvoiceInfo({
    super.key,
    required this.invoice,
    this.showTenant = false,
    this.onViewProof,
  });

  @override
  Widget build(BuildContext context) {
    final i = invoice;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(alignment: Alignment.centerLeft, child: InvoiceStatusChip(invoice: i)),
        const SizedBox(height: 8),
        _row('Periode', periodLabel(i.period)),
        if (showTenant) ...[
          _row('Penyewa', i.tenantName),
          _row('Kamar', i.roomNumber),
        ],
        _row('Nominal', rupiah(i.amount)),
        _row('Jatuh tempo', dmy(i.dueDate)),
        if (i.paidAt != null) _row('Dibayar', dmy(i.paidAt)),
        const SizedBox(height: 16),
        const Text('Riwayat pembayaran', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        if (i.payments.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('Belum ada pembayaran'),
          )
        else
          for (final p in i.payments)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${rupiah(p.amount)} · ${p.statusLabel}'),
              subtitle: Text([
                dmy(p.createdAt),
                if (p.status == 'rejected' && p.rejectReason != null)
                  'Alasan: ${p.rejectReason}',
              ].join('\n')),
              isThreeLine: p.status == 'rejected' && p.rejectReason != null,
              trailing: onViewProof == null
                  ? null
                  : TextButton(
                      onPressed: () => onViewProof!(p),
                      child: const Text('Lihat bukti'),
                    ),
            ),
      ],
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 110, child: Text(label, style: const TextStyle(color: Colors.grey))),
            Expanded(child: Text(value)),
          ],
        ),
      );
}