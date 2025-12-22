import 'package:flutter/material.dart';

class PassengerSelectionPage extends StatefulWidget {
  final int people;
  final int seatClass; 

  const PassengerSelectionPage({
    super.key,
    required this.people,
    required this.seatClass,
  });

  @override
  State<PassengerSelectionPage> createState() => _PassengerSelectionPageState();
}

class _PassengerSelectionPageState extends State<PassengerSelectionPage> {
  late int people;
  late int seatClass; // 0 = phổ thông, 1 = thương gia

  final List<String> seatClasses = [
    "Phổ thông",
    "Thương gia",
  ];

  @override
  void initState() {
    super.initState();
    people = widget.people;
    seatClass = widget.seatClass;
  }

  void _updateCount(String type, bool increment) {
    setState(() {
      if (type == "Người") {
        people = (increment ? people + 1 : people - 1).clamp(1, 9);
      }
    });
  }

  Widget _counterRow(String label, String ageRange, int value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            Text(ageRange, style: const TextStyle(color: Colors.grey)),
          ]),
          Row(children: [
            _circleButton(Icons.remove, () => _updateCount(label, false)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('$value',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            _circleButton(Icons.add, () => _updateCount(label, true)),
          ]),
        ],
      ),
    );
  }

  Widget _circleButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey.shade400),
        ),
        child: Icon(icon, size: 18),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color primary = const Color(0xFF6366F1);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "$people Hành Khách, ${seatClasses[seatClass]}",
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // hạng ghế
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: List.generate(seatClasses.length, (index) {
                final selected = seatClass == index;
                return ChoiceChip(
                  label: Text(seatClasses[index]),
                  selected: selected,
                  onSelected: (_) => setState(() => seatClass = index),
                  selectedColor: primary.withOpacity(0.1),
                  labelStyle: TextStyle(
                    color: selected ? primary : Colors.black87,
                    fontWeight:
                        selected ? FontWeight.bold : FontWeight.normal,
                  ),
                  side: BorderSide(
                    color: selected ? primary : Colors.grey.shade300,
                    width: 1.5,
                  ),
                );
              }),
            ),
          ),
          const Divider(),
          _counterRow("Người", "(>11 tuổi)", people),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context, {
                  "people": people,
                  "seatClass": seatClass,
                });
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                backgroundColor: primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text("Tiếp tục",
                  style: TextStyle(fontSize: 18, color: Colors.white)),
            ),
          )
        ],
      ),
    );
  }
}
