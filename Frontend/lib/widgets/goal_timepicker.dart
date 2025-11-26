import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class GoalTimePickerField extends StatefulWidget {
  final Function(int hours, int minutes)? onTimeSelected;

  const GoalTimePickerField({super.key, this.onTimeSelected});

  @override
  State<GoalTimePickerField> createState() => _GoalTimePickerFieldState();
}

class _GoalTimePickerFieldState extends State<GoalTimePickerField> {
  int selectedHours = 0;
  int selectedMinutes = 0;

  void _showTimePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      builder: (BuildContext context) {
        return SizedBox(
          height: 250,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: CupertinoPicker(
                  itemExtent: 40,
                  onSelectedItemChanged: (int value) {
                    setState(() => selectedHours = value);
                    widget.onTimeSelected?.call(selectedHours, selectedMinutes);
                  },
                  children: List<Widget>.generate(
                    100,
                    (index) => Center(child: Text('$index h')),
                  ),
                ),
              ),
              Expanded(
                child: CupertinoPicker(
                  itemExtent: 40,
                  onSelectedItemChanged: (int value) {
                    setState(() => selectedMinutes = value * 5);
                    widget.onTimeSelected?.call(selectedHours, selectedMinutes);
                  },
                  children: List<Widget>.generate(
                    12,
                    (index) => Center(child: Text('${index * 5} m')),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showTimePicker(context),
      child: AbsorbPointer(
        child: TextField(
          readOnly: true,
          decoration: const InputDecoration(
            labelText: 'Select Time',
            prefixIcon: Icon(Icons.timer, color: Color(0xFF3B8359)),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF3B8359), width: 2),
            ),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.grey, width: 1),
            ),
          ),
          controller: TextEditingController(
            text:
                '${selectedHours.toString().padLeft(2, '0')}h : ${selectedMinutes.toString().padLeft(2, '0')}m',
          ),
        ),
      ),
    );
  }
}
