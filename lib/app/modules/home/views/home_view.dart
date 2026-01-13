import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../widgets/bottom_navigation_widget.dart';
import '../../../controllers/attendance_controller.dart';
import '../../../controllers/break_controller.dart';
import '../../../controllers/location_controller.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../auth/views/auth_view.dart';
import '../../client_visit/views/client_visit_view.dart';
import '../../dashboard_web/views/dashboard_web_view.dart';

class HomeView extends StatefulWidget {
  final String? employeeName;

  const HomeView({super.key, this.employeeName});

  @override
  _HomeViewState createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  String _statusText = 'You are currently checked out.';
  bool _isCheckedIn = false;
  bool _isOnBreak = false; // NEW: Track break status
  bool _isLoading = false;
  int _selectedIndex = 0;
  String? _webUrl;

  DateTime? _captureTime;
  String _fullAddress = 'Address will appear here';
  String _displayName = 'User';

  final AuthController _authController = AuthController();
  final LocationController _locationController = LocationController();
  final AttendanceController _attendanceController = AttendanceController();
  final BreakController _breakController = BreakController();

  Future<void> _restoreBreakState() async {
    try {
      final res = await _breakController.getBreakStatus();

      debugPrint('PARSED BREAK STATUS => $res');

      if (!mounted) return;

      bool onBreak = false;

      // ✅ ONLY check `success`
      if (res['success'] == true && res['data'] is Map) {
        onBreak = res['data']['is_on_break'] == true;
      }

      setState(() {
        _isOnBreak = onBreak;
        _statusText = onBreak
            ? 'You are currently on break.'
            : (_isCheckedIn
                  ? 'You are currently checked in.'
                  : 'You are currently checked out.');
      });
    } catch (e, st) {
      debugPrint('Error restoring break state: $e\n$st');
    }
  }

  @override
  void initState() {
    super.initState();
    _initUserData();
    _initializeState();
  }

  Future<void> _initializeState() async {
    await _loadInitialStatus(); // attendance first
    await _restoreBreakState(); // break second
  }

  Future<void> _initUserData() async {
    if (widget.employeeName != null && widget.employeeName!.trim().isNotEmpty) {
      setState(() => _displayName = widget.employeeName!.trim());
      debugPrint('HomeView: using constructor employeeName: $_displayName');
    }

    try {
      final name = await _authController.getEmployeeName();
      debugPrint('HomeView: AuthController.getEmployeeName() returned: $name');
      if (name != null && name.trim().isNotEmpty) {
        setState(() => _displayName = name.trim());
      }
    } catch (e, st) {
      debugPrint('HomeView: error fetching employee name: $e\n$st');
    }
  }

  Future<void> _loadInitialStatus() async {
    setState(() => _isLoading = true);
    try {
      final res = await _attendanceController.getStatus();
      debugPrint('=== getStatus response ===');
      debugPrint('Full response: $res');
      debugPrint('Success: ${res['success']}');
      debugPrint('Attendance Status: ${res['attendance_status']}');
      debugPrint('Data: ${res['data']}');

      if (res['success'] == true && res['data'] != null) {
        final data = res['data'];

        final status = (data['status'] ?? 'checked_out')
            .toString()
            .toLowerCase();
        debugPrint('Parsed status from data.status: $status');

        final createdAtRaw = data['created_at'] ?? data['createdAt'];

        DateTime createdAt;
        try {
          createdAt = createdAtRaw != null
              ? DateTime.parse(createdAtRaw.toString()).toLocal()
              : DateTime.now();
        } catch (e) {
          debugPrint('getStatus parse error: $e value: $createdAtRaw');
          createdAt = DateTime.now();
        }

        setState(() {
          _isCheckedIn = (status == 'checked_in');
          _captureTime = createdAt;
          _fullAddress =
              data['location_in'] ??
              data['location_out'] ??
              'Address not available';
          _statusText = _isCheckedIn
              ? 'You are currently checked in.'
              : 'You are currently checked out.';
        });

        debugPrint('UI State updated: _isCheckedIn = $_isCheckedIn');
      } else {
        debugPrint('No attendance data or success is false');
        setState(() {
          _isCheckedIn = false;
          _statusText = 'You are currently checked out.';
        });
      }
    } catch (e, st) {
      debugPrint('Error in _loadInitialStatus: $e\n$st');
      setState(() {
        _isCheckedIn = false;
        _statusText = 'You are currently checked out.';
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleCheckIn() async {
    debugPrint('Check-in button tapped');
    setState(() => _isLoading = true);

    final locationData = await _locationController.fetchCurrentLocation();
    debugPrint('Fetched location: $locationData');

    final response = await _attendanceController.checkIn();
    debugPrint('Check-in API response: $response');

    if (response['success'] == true) {
      final data = response['data'];
      final createdAtRaw = data != null
          ? (data['created_at'] ?? data['createdAt'])
          : null;
      DateTime createdAt;
      try {
        createdAt = createdAtRaw != null
            ? DateTime.parse(createdAtRaw.toString()).toLocal()
            : DateTime.now();
      } catch (_) {
        createdAt = DateTime.now();
      }

      setState(() {
        _isCheckedIn = true;
        _isOnBreak = false; // Reset break status on check-in
        _captureTime = createdAt;
        _statusText = 'You are currently checked in.';
        _fullAddress = data != null
            ? (data['location_in'] ??
                  locationData?.address ??
                  'Address not available')
            : (locationData?.address ?? 'Address not available');
        _isLoading = false;
      });

      _showSnackBar(
        response['message'] ?? 'Check-in successful! Location captured.',
        Colors.green,
      );
    } else {
      setState(() => _isLoading = false);
      if (response['statusCode'] == 401) {
        _showSnackBar('Not authenticated. Please login.', Colors.red);
      } else if (response['statusCode'] == 422) {
        final msg = response['message'] ?? 'Validation failed';
        _showSnackBar('Check-in failed: $msg', Colors.orange);
      } else {
        _showSnackBar(
          'Check-in failed: ${response['message'] ?? 'Unknown error'}',
          Colors.red,
        );
      }
    }
  }

  Future<void> _handleCheckOut() async {
    debugPrint('Check-out button tapped');
    setState(() => _isLoading = true);

    final locationData = await _locationController.fetchCurrentLocation();
    debugPrint('Fetched location: $locationData');

    final response = await _attendanceController.checkOut();
    debugPrint('Check-out API response: $response');

    if (response['success'] == true) {
      final data = response['data'];
      final createdAtRaw = data != null
          ? (data['updated_at'] ?? data['created_at'])
          : null;
      DateTime createdAt;
      try {
        createdAt = createdAtRaw != null
            ? DateTime.parse(createdAtRaw.toString()).toLocal()
            : DateTime.now();
      } catch (_) {
        createdAt = DateTime.now();
      }

      setState(() {
        _isCheckedIn = false;
        _isOnBreak = false; // Reset break status on check-out
        _captureTime = createdAt;
        _statusText = 'You are currently checked out.';
        _fullAddress = data != null
            ? (data['location_out'] ??
                  locationData?.address ??
                  'Address not available')
            : (locationData?.address ?? 'Address not available');
        _isLoading = false;
      });

      _showSnackBar(
        response['message'] ?? 'Check-out successful! Location captured.',
        Colors.green,
      );
    } else {
      setState(() => _isLoading = false);
      if (response['statusCode'] == 401) {
        _showSnackBar('Not authenticated. Please login.', Colors.red);
      } else if (response['statusCode'] == 422) {
        final msg = response['message'] ?? 'Validation failed';
        _showSnackBar('Check-out failed: $msg', Colors.orange);
      } else {
        _showSnackBar(
          'Check-out failed: ${response['message'] ?? 'Unknown error'}',
          Colors.red,
        );
      }
    }
  }

  Future<void> _handleBreak() async {
    if (_isOnBreak) {
      // End break (Resume)
      debugPrint('Resume button tapped - ending break');
      setState(() => _isLoading = true);

      final response = await _breakController.endBreak();

      setState(() => _isLoading = false);

      if (response['success'] == true) {
        final data = response['data'];
        final duration = data?['duration'] ?? 0;

        setState(() {
          _isOnBreak = false;
          _statusText = 'You are currently checked in.';
        });

        _showSnackBar('Break ended. Duration: $duration minutes', Colors.green);
      } else {
        _showSnackBar(response['message'] ?? 'Failed to end break', Colors.red);
      }
    } else {
      // Start break
      debugPrint('Break button tapped - starting break');
      setState(() => _isLoading = true);

      final response = await _breakController.startBreak();

      setState(() => _isLoading = false);

      if (response['success'] == true) {
        setState(() {
          _isOnBreak = true;
          _statusText = 'You are currently on break.';
        });

        _showSnackBar(
          response['message'] ?? 'Break started. Enjoy your rest!',
          Colors.orange,
        );
      } else {
        _showSnackBar(
          response['message'] ?? 'Failed to start break',
          Colors.red,
        );
      }
    }
  }

  Future<void> _handleAddVisit() async {
    debugPrint('Add Visit button tapped');

    // Show the popup
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const ClientVisitPopup(),
    );

    // If visits were saved successfully
    if (result == true) {
      _showSnackBar('Client visits saved successfully!', Colors.green);
    }
  }

  void _handleLogout() async {
    debugPrint('Logout button tapped');
    await _authController.logout();
    debugPrint('Logged out, navigating to LoginScreen');
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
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

  Widget _buildActionTile({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    required bool isEnabled,
  }) {
    return GestureDetector(
      onTap: isEnabled && !_isLoading ? onTap : null,
      child: Container(
        decoration: BoxDecoration(
          color: isEnabled ? color : Colors.grey[300],
          borderRadius: BorderRadius.circular(16),
          boxShadow: isEnabled
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    spreadRadius: 1,
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 48,
              color: isEnabled ? Colors.white : Colors.grey[600],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isEnabled ? Colors.white : Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeContent() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _buildActionTile(
                  title: 'Clock-In',
                  icon: Icons.login,
                  color: const Color(0xFF137FEC),
                  onTap: _handleCheckIn,
                  isEnabled: !_isCheckedIn,
                ),
                _buildActionTile(
                  title: _isOnBreak ? 'Resume' : 'Break',
                  icon: _isOnBreak ? Icons.play_arrow : Icons.coffee,
                  color: _isOnBreak
                      ? const Color(0xFF4CAF50)
                      : const Color(0xFFFF9800),
                  onTap: _handleBreak,
                  isEnabled: _isCheckedIn,
                ),
                _buildActionTile(
                  title: 'Add Visit',
                  icon: Icons.add_location_alt,
                  color: const Color(0xFF9C27B0),
                  onTap: _handleAddVisit,
                  isEnabled: _isCheckedIn && !_isOnBreak,
                ),
                _buildActionTile(
                  title: 'Check-Out',
                  icon: Icons.logout,
                  color: const Color(0xFFF44336),
                  onTap: _handleCheckOut,
                  isEnabled: _isCheckedIn && !_isOnBreak,
                ),
              ],
            ),

            const SizedBox(height: 24),

            Text(
              _statusText,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 16),

            if (_captureTime != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.location_on, color: Color(0xFF137FEC)),
                        SizedBox(width: 8),
                        Text(
                          'Location Details',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      DateFormat(
                        'dd MMM yyyy, hh:mm:ss a',
                      ).format(_captureTime!),
                    ),
                    const SizedBox(height: 12),
                    Text(_fullAddress),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F8),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // Welcome row with employee name and logout
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: const Color(0xFF137FEC),
                        backgroundImage: NetworkImage(
                          'https://ui-avatars.com/api/?name=$_displayName',
                        ),
                      ),

                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Welcome, $_displayName',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0D141B),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.logout),
                        onPressed: _handleLogout,
                      ),
                    ],
                  ),
                ),

                // Attendance UI with tiles
                Expanded(
                  child: _webUrl == null
                      ? _buildHomeContent()
                      : DashboardWebView(url: _webUrl!), // ✅ FIXED
                ),

                BottomNavigationWidget(
                  selectedIndex: _selectedIndex,
                  onTap: (index) {
                    setState(() {
                      _selectedIndex = index;

                      if (index == 0) {
                        _webUrl = null;
                      } else if (index == 1) {
                        _webUrl = 'https://hrms.turnkeyinfotech.live/dashboard';
                      } else if (index == 2) {
                        _webUrl =
                            'https://hrms.turnkeyinfotech.live/attendanceemployee';
                      } else if (index == 3) {
                        _webUrl = 'https://hrms.turnkeyinfotech.live/holiday';
                      }
                    });
                  },
                ),
              ],
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}
