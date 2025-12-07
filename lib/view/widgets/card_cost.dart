part of 'widgets.dart';

// Widget untuk menampilkan informasi biaya pengiriman dalam bentuk card
class CardCost extends StatefulWidget {
  final Costs cost;

  /// Icon (default: truk untuk domestic)
  final IconData leadingIcon;

  /// Jika true, saat diklik akan memunculkan bottom sheet detail.
  /// Untuk international bisa di-set false.
  final bool enableBottomSheet;

  /// Mengatur label teks estimasi:
  final bool isInternational;

  const CardCost(
    this.cost, {
    super.key,
    this.leadingIcon = Icons.local_shipping,
    this.enableBottomSheet = true,
    this.isInternational = false,
  });

  @override
  State<CardCost> createState() => _CardCostState();
}

class _CardCostState extends State<CardCost> {
  // Memformat angka menjadi mata uang Rupiah
  String rupiahMoneyFormatter(int? value) {
    if (value == null) return "Rp0,00";
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 2,
    );
    return formatter.format(value);
  }

  // Memformat satuan "day" menjadi "hari" pada estimasi pengiriman
  String formatEtd(String? etd) {
    if (etd == null || etd.isEmpty) return '-';
    return etd.replaceAll('day', 'hari').replaceAll('days', 'hari');
  }

  @override
  Widget build(BuildContext context) {
    final Costs cost = widget.cost;

    // label untuk estimasi (beda domestic vs international)
    final String estimasiLabel =
        widget.isInternational ? "Estimasi: " : "Estimasi sampai: ";

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.blue[800]!),
      ),
      margin: const EdgeInsetsDirectional.symmetric(
        vertical: 8,
        horizontal: 16,
      ),
      color: Colors.white,
      child: ListTile(
        // how bottom sheet
        onTap: widget.enableBottomSheet
            ? () {
                showCostBottomSheet(context, cost);
              }
            : null,
        title: Text(
          "${cost.name}: ${cost.service}",
          style: TextStyle(
            color: Colors.blue[800],
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Biaya: ${rupiahMoneyFormatter(cost.cost)}",
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "$estimasiLabel${formatEtd(cost.etd)}",
              style: TextStyle(color: Colors.green[800]),
            ),
          ],
        ),
        leading: CircleAvatar(
          backgroundColor: Colors.blue[50],
          child: Icon(
            widget.leadingIcon, // bisa truk atau pesawat
            color: Colors.blue[800],
          ),
        ),
      ),
    );
  }
}
