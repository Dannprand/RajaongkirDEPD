part of 'pages.dart';

class InternationalPage extends StatefulWidget {
  const InternationalPage({super.key});

  @override
  State<InternationalPage> createState() => _InternationalPageState();
}

class _InternationalPageState extends State<InternationalPage> {
  late HomeViewModel hvm;

  /// controller
  final TextEditingController weightController =
      TextEditingController(text: "3000");
  final TextEditingController searchCountryController =
      TextEditingController();

  /// dropdown list courier
  final List<String> courierOptions = ["tiki", "jne", "pos", "lion"];
  String selectedCourier = "tiki";

  /// origin selection
  int? selectedProvinceOriginId;
  int? selectedCityOriginId;

  /// destination international
  List<Map<String, dynamic>> searchResult = [];
  Map<String, dynamic>? selectedCountry;

  @override
  void initState() {
    super.initState();

    hvm = Provider.of<HomeViewModel>(context, listen: false);

    /// load province list if not loaded yet
    if (hvm.provinceList.status == Status.notStarted) {
      hvm.getProvinceList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                _buildFormCard(),
                const SizedBox(height: 16),
                _buildResultCard(),
              ],
            ),
          ),

          /// overlay loading
          Consumer<HomeViewModel>(
            builder: (_, vm, __) {
              if (vm.isLoadingInternational) {
                return Container(
                  color: Colors.black38,
                  child: const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }

  // Form card
  Widget _buildFormCard() {
    return Card(
      elevation: 2,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCourierAndWeight(),
            const SizedBox(height: 24),
            _buildOriginSection(),
            const SizedBox(height: 24),
            _buildDestinationInternational(),
            const SizedBox(height: 20),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  // Courier & Weight
  Widget _buildCourierAndWeight() {
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField(
            value: selectedCourier,
            items: courierOptions
                .map(
                  (c) => DropdownMenuItem(
                    value: c,
                    child: Text(c.toUpperCase()),
                  ),
                )
                .toList(),
            onChanged: (val) {
              setState(() => selectedCourier = val ?? "tiki");
            },
            decoration: const InputDecoration(labelText: "Courier"),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: TextFormField(
            controller: weightController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: "Berat (gr)"),
          ),
        ),
      ],
    );
  }

  // origin (Indonesia)
  Widget _buildOriginSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Origin (Indonesia)",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),

        // Province Dropdown
        Consumer<HomeViewModel>(
          builder: (_, vm, __) {
            if (vm.provinceList.status == Status.loading) {
              return const LinearProgressIndicator();
            }
            if (vm.provinceList.status == Status.error) {
              return Text("Error: ${vm.provinceList.message}",
                  style: const TextStyle(color: Colors.red));
            }

            final provinces = vm.provinceList.data ?? [];

            return DropdownButtonFormField<int>(
              value: selectedProvinceOriginId,
              hint: const Text("Pilih provinsi"),
              items: provinces
                  .map(
                    (p) =>
                        DropdownMenuItem(value: p.id, child: Text(p.name!)),
                  )
                  .toList(),
              onChanged: (val) {
                setState(() {
                  selectedProvinceOriginId = val;
                  selectedCityOriginId = null;
                });
                if (val != null) vm.getCityOriginList(val);
              },
            );
          },
        ),
        const SizedBox(height: 8),

        // city Dropdown
        Consumer<HomeViewModel>(
          builder: (_, vm, __) {
            if (vm.cityOriginList.status == Status.notStarted) {
              return const Text("Pilih provinsi terlebih dahulu",
                  style: TextStyle(color: Colors.grey));
            }
            if (vm.cityOriginList.status == Status.loading) {
              return const LinearProgressIndicator();
            }
            if (vm.cityOriginList.status == Status.error) {
              return Text(vm.cityOriginList.message ?? "Error",
                  style: const TextStyle(color: Colors.red));
            }

            final cities = vm.cityOriginList.data ?? [];

            return DropdownButtonFormField<int>(
              value: selectedCityOriginId,
              hint: const Text("Pilih kota"),
              items: cities
                  .map(
                    (c) =>
                        DropdownMenuItem(value: c.id, child: Text(c.name!)),
                  )
                  .toList(),
              onChanged: (val) => setState(() => selectedCityOriginId = val),
            );
          },
        ),
      ],
    );
  }

  // Destination International
  Widget _buildDestinationInternational() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Destination (International)",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),

        TextField(
          controller: searchCountryController,
          decoration: const InputDecoration(
            hintText: "Cari negara (min 3 karakter)",
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (value) {
            if (value.length >= 3) {
              hvm.getInternationalDestination(value);
            }
            setState(() {});
          },
        ),

        // Results list
        Consumer<HomeViewModel>(
          builder: (_, vm, __) {
            if (vm.internationalDestinationList.status == Status.loading &&
                searchCountryController.text.length >= 3) {
              return const Padding(
                padding: EdgeInsets.all(12),
                child: LinearProgressIndicator(),
              );
            }

            if (vm.internationalDestinationList.status == Status.completed &&
                searchCountryController.text.length >= 3) {
              final list = vm.internationalDestinationList.data ?? [];

              return Column(
                  children: list.map((country) {
                final isSelected = selectedCountry != null &&
                    selectedCountry!['country_id'] == country['country_id'];

                return InkWell(
                  onTap: () {
                    setState(() {
                      selectedCountry = country;
                      searchCountryController.text =
                          country['country_name'] ?? '';
                    });
                  },
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    margin: const EdgeInsets.only(top: 6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.blue.shade50
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Expanded(child: Text(country['country_name'])),
                        if (isSelected)
                          const Icon(Icons.check, color: Colors.blue),
                      ],
                    ),
                  ),
                );
              }).toList());
            }

            return const SizedBox.shrink();
          },
        )
      ],
    );
  }

  // submit button
  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          if (selectedCityOriginId == null || selectedCountry == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Pilih origin & destination"),
                backgroundColor: Colors.red,
              ),
            );
            return;
          }

          hvm.checkInternationalCost(
            origin: selectedCityOriginId!.toString(),
            destination: selectedCountry!["country_id"].toString(),
            weight: int.parse(weightController.text),
            courier: selectedCourier,
          );
        },
        child: const Text("Hitung Ongkir Internasional"),
      ),
    );
  }

// Result card
  Widget _buildResultCard() {
  return Card(
    color: Colors.blue.shade50,
    elevation: 2,
    child: Consumer<HomeViewModel>(
      builder: (_, vm, __) {
        switch (vm.internationalCostList.status) {
          case Status.loading:
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );

          case Status.error:
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Text(vm.internationalCostList.message ?? "Error",
                  style: const TextStyle(color: Colors.red)),
            );

          case Status.completed:
            final list = vm.internationalCostList.data ?? [];

            if (list.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Text("Tidak ada data ongkir."),
              );
            }

            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: list.length,
              itemBuilder: (context, index) {
                final cost = list[index];

                return CardCost(
                  cost,
                  leadingIcon: Icons.flight,  // icon pesawat untuk international
                  enableBottomSheet: false,   // international tidak perlu tap popup
                  isInternational: true,      // "Estimasi:" 
                );
              },
            );

          default:
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                "Pilih origin & destination, lalu klik hitung.",
                style: TextStyle(color: Colors.blue),
              ),
            );
        }
      },
    ),
  );
}

}
