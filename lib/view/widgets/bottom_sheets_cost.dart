part of 'widgets.dart';

void showCostBottomSheet(BuildContext context, Costs cost) {
  String rupiahMoneyFormatter(int? value) {
    if (value == null) return "Rp0,00";
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 2,
    );
    return formatter.format(value);
  }

  String formatEtd(String? etd) {
    if (etd == null || etd.isEmpty) return '-';
    return etd.replaceAll('day', 'hari').replaceAll('days', 'hari');
  }

  showModalBottomSheet(
    context: context,
    isScrollControlled: false,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      final textTheme = Theme.of(context).textTheme;

      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.local_shipping,
                    color: Colors.blue[800],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cost.name ?? '-',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Colors.blue[800],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        (cost.service ?? '').toUpperCase(),
                        style: textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),

            // detail
            _DetailRow(
              label: 'Nama Kurir',
              value: cost.name ?? '-',
            ),
            _DetailRow(
              label: 'Kode',
              value: (cost.code ?? '-').toUpperCase(),
            ),
            _DetailRow(
              label: 'Layanan',
              value: cost.service ?? '-',
            ),
            _DetailRow(
              label: 'Deskripsi',
              value: cost.description ?? '-',
            ),
            _DetailRow(
              label: 'Biaya',
              value: rupiahMoneyFormatter(cost.cost),
            ),
            _DetailRow(
              label: 'Estimasi Pengiriman',
              value: formatEtd(cost.etd),
            ),
          ],
        ),
      );
    },
  );
}

/// Row detail dengan kolom
class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // kolom label dengan lebar tetap supaya rapi
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          // kolom titik dua 
          const SizedBox(
            width: 12,
            child: Text(
              ':',
              textAlign: TextAlign.center,
            ),
          ),
          // kolom value fleksibel
          Expanded(
            child: Text(
              value,
              style: textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
