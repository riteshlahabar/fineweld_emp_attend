import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/client_visit_model.dart';
import '../controllers/client_visit_controller.dart';


class ClientVisitPopup extends StatefulWidget {
  const ClientVisitPopup({super.key});

  @override
  State<ClientVisitPopup> createState() => _ClientVisitPopupState();
}

class _ClientVisitPopupState extends State<ClientVisitPopup> {
  final ClientVisitController _controller = ClientVisitController();
  final List<ClientVisit> _visits = [ClientVisit.empty()];
  final List<Map<String, TextEditingController>> _controllers = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _addControllers();
  }

  @override
  void dispose() {
    _disposeAllControllers();
    super.dispose();
  }

  void _addControllers() {
    _controllers.add({
      'name': TextEditingController(),
      'address': TextEditingController(),
      'time': TextEditingController(text: DateFormat('HH:mm').format(DateTime.now())),
    });
  }

  void _disposeAllControllers() {
    for (var controllerMap in _controllers) {
      controllerMap['name']?.dispose();
      controllerMap['address']?.dispose();
      controllerMap['time']?.dispose();
    }
  }

  void _addNewVisit() {
    setState(() {
      _visits.add(ClientVisit.empty());
      _addControllers();
    });
  }

  void _removeVisit(int index) {
    if (_visits.length > 1) {
      setState(() {
        _controllers[index]['name']?.dispose();
        _controllers[index]['address']?.dispose();
        _controllers[index]['time']?.dispose();
        _controllers.removeAt(index);
        _visits.removeAt(index);
      });
    }
  }

  void _clearAll() {
    setState(() {
      for (var controllerMap in _controllers) {
        controllerMap['name']?.clear();
        controllerMap['address']?.clear();
        controllerMap['time']?.text = DateFormat('HH:mm').format(DateTime.now());
      }
    });
  }

  Future<void> _selectTime(int index) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {
      setState(() {
        _controllers[index]['time']?.text = picked.format(context);
      });
    }
  }

  Future<void> _saveVisits() async {
    // Validate all visits
    List<ClientVisit> validVisits = [];
    for (int i = 0; i < _controllers.length; i++) {
      final name = _controllers[i]['name']?.text.trim() ?? '';
      final address = _controllers[i]['address']?.text.trim() ?? '';
      final time = _controllers[i]['time']?.text.trim() ?? '';

      if (name.isNotEmpty && address.isNotEmpty && time.isNotEmpty) {
        validVisits.add(ClientVisit(
          clientName: name,
          address: address,
          time: time,
        ));
      }
    }

    if (validVisits.isEmpty) {
      _showSnackBar('Please fill in at least one complete visit.', Colors.orange);
      return;
    }

    setState(() => _isLoading = true);

    final response = await _controller.saveVisits(validVisits);

    setState(() => _isLoading = false);

    if (response['success'] == true) {
      _showSnackBar(
        response['message'] ?? '${validVisits.length} visit(s) saved successfully!',
        Colors.green,
      );
      Navigator.of(context).pop(true); // Close popup and return success
    } else {
      _showSnackBar(
        response['message'] ?? 'Failed to save visits',
        Colors.red,
      );
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF137FEC),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.add_location_alt, color: Colors.white, size: 28),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Add Client Visits',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            // Visit Forms List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _controllers.length,
                itemBuilder: (context, index) {
                  return _buildVisitForm(index);
                },
              ),
            ),

            // Action Buttons
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                border: Border(top: BorderSide(color: Colors.grey[300]!)),
              ),
              child: Column(
                children: [
                  // Add More Button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _isLoading ? null : _addNewVisit,
                      icon: const Icon(Icons.add),
                      label: const Text('Add Another Visit'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: const BorderSide(color: Color(0xFF137FEC)),
                        foregroundColor: const Color(0xFF137FEC),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Save and Clear Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _isLoading ? null : _clearAll,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: BorderSide(color: Colors.grey[400]!),
                          ),
                          child: const Text('Clear All'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _saveVisits,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            backgroundColor: const Color(0xFF137FEC),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  'Save Visits',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVisitForm(int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Visit Number and Delete
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Visit ${index + 1}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF137FEC),
                  ),
                ),
                if (_controllers.length > 1)
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                    onPressed: () => _removeVisit(index),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            // Client Name
            TextField(
              controller: _controllers[index]['name'],
              decoration: InputDecoration(
                labelText: 'Client Name',
                prefixIcon: const Icon(Icons.person, color: Color(0xFF137FEC)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF137FEC), width: 2),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Address
            TextField(
              controller: _controllers[index]['address'],
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Address',
                prefixIcon: const Icon(Icons.location_on, color: Color(0xFF137FEC)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF137FEC), width: 2),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Time
            TextField(
              controller: _controllers[index]['time'],
              readOnly: true,
              onTap: () => _selectTime(index),
              decoration: InputDecoration(
                labelText: 'Time',
                prefixIcon: const Icon(Icons.access_time, color: Color(0xFF137FEC)),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.edit, color: Color(0xFF137FEC)),
                  onPressed: () => _selectTime(index),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF137FEC), width: 2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
