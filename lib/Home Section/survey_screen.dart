import 'package:flutter/material.dart';
import '../core/app_colors.dart';

class ScoutTask {
  final String id;
  final String farmerName;
  final String plotId;
  final String division;
  final String section;
  final String village;
  final double acreage;
  final String category;
  final String assignedScout;
  final DateTime dueDate;
  final String priority;
  final String status;
  final String notes;

  ScoutTask({
    required this.id,
    required this.farmerName,
    required this.plotId,
    required this.division,
    required this.section,
    required this.village,
    required this.acreage,
    required this.category,
    required this.assignedScout,
    required this.dueDate,
    required this.priority,
    required this.status,
    required this.notes,
  });

  ScoutTask copyWith({
    String? id,
    String? farmerName,
    String? plotId,
    String? division,
    String? section,
    String? village,
    double? acreage,
    String? category,
    String? assignedScout,
    DateTime? dueDate,
    String? priority,
    String? status,
    String? notes,
  }) {
    return ScoutTask(
      id: id ?? this.id,
      farmerName: farmerName ?? this.farmerName,
      plotId: plotId ?? this.plotId,
      division: division ?? this.division,
      section: section ?? this.section,
      village: village ?? this.village,
      acreage: acreage ?? this.acreage,
      category: category ?? this.category,
      assignedScout: assignedScout ?? this.assignedScout,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      notes: notes ?? this.notes,
    );
  }
}

class WorkAssignScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const WorkAssignScreen({super.key, this.onBack});

  @override
  State<WorkAssignScreen> createState() => _WorkAssignScreenState();
}

class _WorkAssignScreenState extends State<WorkAssignScreen> {
  // Mock Data lists for dynamic dropdown cascades
  final List<String> _divisions = [
    'All Divisions',
    'Trichy Division',
    'Salem Division',
  ];

  final Map<String, List<String>> _sections = {
    'All Divisions': ['All Sections'],
    'Trichy Division': [
      'All Sections',
      'Ariyamangalam Section',
      'Kolianur Section',
      'Pudur Section',
    ],
    'Salem Division': ['All Sections', 'Thulasipatti Section', 'Attur Section'],
  };

  final Map<String, List<String>> _villages = {
    'All Sections': ['All Villages'],
    'Ariyamangalam Section': ['All Villages', 'Ariyamangalam', 'Kattur'],
    'Kolianur Section': ['All Villages', 'Kolianur', 'Melur'],
    'Pudur Section': ['All Villages', 'Pudur', 'Kailasapuram'],
    'Thulasipatti Section': ['All Villages', 'Thulasipatti', 'Omalur'],
    'Attur Section': ['All Villages', 'Attur', 'Valapady'],
  };

  // List of active scouts
  final List<String> _scouts = [
    'Suresh Kumar',
    'Ramesh K',
    'Vikram Singh',
    'Dinesh P',
  ];

  // List of scouting categories
  final List<String> _categories = [
    'NDVI Anomaly Check',
    'Pest Outbreak Inspect',
    'Disease Inspection',
    'Irrigation & Water Stress',
    'General Crop Health',
  ];

  // List of plots available for assignment
  final List<Map<String, dynamic>> _plotsMaster = [
    {
      'plotId': 'RSCL-TRY-0042',
      'farmer': 'Murugan R',
      'village': 'Kolianur',
      'acreage': 2.4,
    },
    {
      'plotId': 'RSCL-TRY-0063',
      'farmer': 'Rajan P',
      'village': 'Thulasipatti',
      'acreage': 3.1,
    },
    {
      'plotId': 'RSCL-TRY-0071',
      'farmer': 'Annamalai S',
      'village': 'Kolianur',
      'acreage': 2.0,
    },
    {
      'plotId': 'RSCL-TRY-0114',
      'farmer': 'Palani M',
      'village': 'Kolianur',
      'acreage': 2.8,
    },
    {
      'plotId': 'RSCL-TRY-0127',
      'farmer': 'Ramu S',
      'village': 'Thulasipatti',
      'acreage': 1.9,
    },
    {
      'plotId': 'RSCL-TRY-0138',
      'farmer': 'Krishnan V',
      'village': 'Pudur',
      'acreage': 2.2,
    },
    {
      'plotId': 'RSCL-TRY-0145',
      'farmer': 'Muthu P',
      'village': 'Kolianur',
      'acreage': 3.0,
    },
    {
      'plotId': 'RSCL-SLM-0081',
      'farmer': 'Saravanan K',
      'village': 'Attur',
      'acreage': 4.2,
    },
    {
      'plotId': 'RSCL-TRY-0099',
      'farmer': 'Karthik S',
      'village': 'Ariyamangalam',
      'acreage': 1.5,
    },
  ];

  // Form State variables
  String _formDivision = 'Trichy Division';
  String _formSection = 'Kolianur Section';
  String _formVillage = 'Kolianur';
  Map<String, dynamic>? _formSelectedPlot;
  String _formScout = 'Suresh Kumar';
  String _formCategory = 'NDVI Anomaly Check';
  String _formPriority = 'High';
  DateTime _formDueDate = DateTime.now().add(const Duration(days: 3));
  final TextEditingController _notesController = TextEditingController();

  // Screen State variables for filtering and search
  String _filterDivision = 'All Divisions';
  String _filterSection = 'All Sections';
  String _filterVillage = 'All Villages';
  String _filterStatus = 'All'; // All, Pending, In Progress, Completed
  String _searchQuery = "";
  final TextEditingController _searchController = TextEditingController();

  // Master task list
  late List<ScoutTask> _tasks;

  @override
  void initState() {
    super.initState();
    // Default initial tasks
    _tasks = [
      ScoutTask(
        id: '1',
        farmerName: 'Annamalai S',
        plotId: 'RSCL-TRY-0071',
        division: 'Trichy Division',
        section: 'Kolianur Section',
        village: 'Kolianur',
        acreage: 2.0,
        category: 'Pest Outbreak Inspect',
        assignedScout: 'Suresh Kumar',
        dueDate: DateTime.now().add(const Duration(days: 1)),
        priority: 'High',
        status: 'In Progress',
        notes:
            'Check for late tillering leaf-folder pest damage. Take photos of central stem.',
      ),
      ScoutTask(
        id: '2',
        farmerName: 'Ramu S',
        plotId: 'RSCL-TRY-0127',
        division: 'Trichy Division',
        section: 'Kolianur Section',
        village: 'Thulasipatti',
        acreage: 1.9,
        category: 'NDVI Anomaly Check',
        assignedScout: 'Ramesh K',
        dueDate: DateTime.now().add(const Duration(days: 4)),
        priority: 'Medium',
        status: 'Pending',
        notes:
            'NDVI dropped by 0.13. Check if water stress or weed growth is present.',
      ),
      ScoutTask(
        id: '3',
        farmerName: 'Palani M',
        plotId: 'RSCL-TRY-0114',
        division: 'Trichy Division',
        section: 'Kolianur Section',
        village: 'Kolianur',
        acreage: 2.8,
        category: 'Disease Inspection',
        assignedScout: 'Vikram Singh',
        dueDate: DateTime.now().subtract(const Duration(days: 1)),
        priority: 'Low',
        status: 'Completed',
        notes:
            'Yellowing of leaves in block B. Survey completed, nitrogen deficiency diagnosed.',
      ),
    ];

    // Set initial plot selection for form
    _updateFormSelectedPlot();
  }

  @override
  void dispose() {
    _notesController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _updateFormSelectedPlot() {
    final available = _plotsMaster
        .where((p) => p['village'] == _formVillage)
        .toList();
    if (available.isNotEmpty) {
      _formSelectedPlot = available.first;
    } else {
      _formSelectedPlot = null;
    }
  }

  // Filter Tasks dynamically based on UI selection
  List<ScoutTask> get _filteredTasks {
    return _tasks.where((task) {
      final matchesSearch =
          task.farmerName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          task.plotId.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          task.assignedScout.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesDivision =
          _filterDivision == 'All Divisions' ||
          task.division == _filterDivision;
      final matchesSection =
          _filterSection == 'All Sections' || task.section == _filterSection;
      final matchesVillage =
          _filterVillage == 'All Villages' || task.village == _filterVillage;

      final matchesStatus =
          _filterStatus == 'All' || task.status == _filterStatus;

      return matchesSearch &&
          matchesDivision &&
          matchesSection &&
          matchesVillage &&
          matchesStatus;
    }).toList();
  }

  // Handle addition of a new scouting task
  void _assignTask() {
    if (_formSelectedPlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a valid plot for assignment'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final newTask = ScoutTask(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      farmerName: _formSelectedPlot!['farmer'],
      plotId: _formSelectedPlot!['plotId'],
      division: _formDivision,
      section: _formSection,
      village: _formVillage,
      acreage: _formSelectedPlot!['acreage'],
      category: _formCategory,
      assignedScout: _formScout,
      dueDate: _formDueDate,
      priority: _formPriority,
      status: 'Pending',
      notes: _notesController.text.trim().isEmpty
          ? 'General scouting visit'
          : _notesController.text.trim(),
    );

    setState(() {
      _tasks.insert(0, newTask);
      _notesController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Text('Task successfully assigned to $_formScout!'),
          ],
        ),
        backgroundColor: AppConstants.primaryGreenDark,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 750;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FBF9),
      appBar: AppBar(
        backgroundColor: AppConstants.primaryGreenDark,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            if (widget.onBack != null) {
              widget.onBack!();
            }
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Work Assign',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            // Text(
            //   'Scout land, division-section assignments',
            //   style: TextStyle(color: Colors.white70, fontSize: 12),
            // ),
          ],
        ),
      ),
      body: SafeArea(
        child: isTablet ? _buildTabletLayout() : _buildMobileLayout(),
      ),
      floatingActionButton: isTablet
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _showAssignSheet(context),
              backgroundColor: AppConstants.primaryGreenDark,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                'Assign Scout',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),
    );
  }

  // Tablet Layout: Split screen (List & Filter on Left, Assign Form on Right)
  Widget _buildTabletLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Column: Filter & Task List
        Expanded(
          flex: 6,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 16.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSearchAndFiltersCard(),
                const SizedBox(height: 16),
                _buildTaskListHeader(),
                const SizedBox(height: 12),
                Expanded(child: _buildTaskListBody()),
              ],
            ),
          ),
        ),
        // Divider
        Container(
          width: 1,
          color: Colors.grey.shade300,
          margin: const EdgeInsets.symmetric(vertical: 16),
        ),
        // Right Column: Assign Form Card
        Expanded(
          flex: 4,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              color: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'ASSIGN NEW TASK',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.textDarkNavy,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Setup scouting requirements and deploy field personnel.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const Divider(height: 24),
                    _buildAssignmentForm(),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _assignTask,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppConstants.primaryGreenDark,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Assign Scout Land',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Mobile Layout: Single Scrollable Column with Floating Assign Sheet
  Widget _buildMobileLayout() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSearchAndFiltersCard(),
          const SizedBox(height: 16),
          _buildTaskListHeader(),
          const SizedBox(height: 12),
          Expanded(child: _buildTaskListBody()),
        ],
      ),
    );
  }

  // Floating Bottom Sheet for mobile assignment
  void _showAssignSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.only(
                top: 20,
                left: 20,
                right: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Assign Scouting Task',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.textDarkNavy,
                      ),
                    ),
                    const Divider(height: 20),

                    // Division dropdown in sheet
                    _buildFormDropdown(
                      label: 'DIVISION',
                      value: _formDivision,
                      items: _divisions.sublist(1), // Exclude 'All'
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() {
                            _formDivision = val;
                            _formSection = _sections[val]!.firstWhere(
                              (e) => e != 'All Sections',
                            );
                            final availableVils = _villages[_formSection]!;
                            _formVillage = availableVils.firstWhere(
                              (e) => e != 'All Villages',
                            );
                            _updateFormSelectedPlot();
                          });
                          setState(() {});
                        }
                      },
                    ),

                    // Section dropdown in sheet
                    _buildFormDropdown(
                      label: 'SECTION',
                      value: _formSection,
                      items: _sections[_formDivision]!
                          .where((e) => e != 'All Sections')
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() {
                            _formSection = val;
                            final availableVils = _villages[val]!;
                            _formVillage = availableVils.firstWhere(
                              (e) => e != 'All Villages',
                            );
                            _updateFormSelectedPlot();
                          });
                          setState(() {});
                        }
                      },
                    ),

                    // Village dropdown in sheet
                    _buildFormDropdown(
                      label: 'VILLAGE',
                      value: _formVillage,
                      items: _villages[_formSection]!
                          .where((e) => e != 'All Villages')
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() {
                            _formVillage = val;
                            _updateFormSelectedPlot();
                          });
                          setState(() {});
                        }
                      },
                    ),

                    // Plot dropdown in sheet
                    _buildFormPlotDropdown(setModalState),

                    // Scout dropdown
                    _buildFormDropdown(
                      label: 'ASSIGN TO (FIELD SCOUT)',
                      value: _formScout,
                      items: _scouts,
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => _formScout = val);
                          setState(() => _formScout = val);
                        }
                      },
                    ),

                    // Category dropdown
                    _buildFormDropdown(
                      label: 'SCOUTING CATEGORY',
                      value: _formCategory,
                      items: _categories,
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => _formCategory = val);
                          setState(() => _formCategory = val);
                        }
                      },
                    ),

                    // Priority and due date row
                    Row(
                      children: [
                        Expanded(
                          child: _buildFormDropdown(
                            label: 'PRIORITY',
                            value: _formPriority,
                            items: const ['Low', 'Medium', 'High'],
                            onChanged: (val) {
                              if (val != null) {
                                setModalState(() => _formPriority = val);
                                setState(() => _formPriority = val);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'DUE DATE',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: AppConstants.textMutedGrey,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 6),
                              OutlinedButton.icon(
                                icon: const Icon(
                                  Icons.calendar_month,
                                  size: 16,
                                ),
                                label: Text(
                                  '${_formDueDate.day}/${_formDueDate.month}/${_formDueDate.year}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  foregroundColor: AppConstants.textDarkNavy,
                                  side: BorderSide(color: Colors.grey.shade300),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: () async {
                                  final selected = await showDatePicker(
                                    context: context,
                                    initialDate: _formDueDate,
                                    firstDate: DateTime.now(),
                                    lastDate: DateTime.now().add(
                                      const Duration(days: 30),
                                    ),
                                  );
                                  if (selected != null) {
                                    setModalState(
                                      () => _formDueDate = selected,
                                    );
                                    setState(() => _formDueDate = selected);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Notes input
                    const Text(
                      'SPECIAL INSTRUCTIONS / NOTES',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.textMutedGrey,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _notesController,
                      maxLines: 2,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Describe anomalies, signs to check for...',
                        contentPadding: const EdgeInsets.all(12),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(
                            color: AppConstants.primaryGreenDark,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Action Button
                    ElevatedButton(
                      onPressed: () {
                        _assignTask();
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppConstants.primaryGreenDark,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Assign Scout to Land',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Build filters and search widget
  Widget _buildSearchAndFiltersCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Search Input
          TextField(
            controller: _searchController,
            onChanged: (val) {
              setState(() {
                _searchQuery = val;
              });
            },
            decoration: InputDecoration(
              hintText: 'Search active visits (farmer, plot, scout)...',
              hintStyle: TextStyle(
                color: Colors.grey.shade400,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              prefixIcon: const Icon(
                Icons.search,
                color: AppConstants.primaryGreenDark,
              ),
              filled: true,
              fillColor: const Color(0xFFF5F5F5),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(
                  color: AppConstants.primaryGreenDark,
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Filters row: Cascade Dropdowns (Division -> Section -> Village)
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 500;
              final dropdowns = [
                // Division
                Expanded(
                  child: _buildFilterDropdownItem(
                    label: 'Division',
                    value: _filterDivision,
                    items: _divisions,
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _filterDivision = val;
                          _filterSection = 'All Sections';
                          _filterVillage = 'All Villages';
                        });
                      }
                    },
                  ),
                ),
                SizedBox(width: isWide ? 8 : 4),
                // Section
                Expanded(
                  child: _buildFilterDropdownItem(
                    label: 'Section',
                    value: _filterSection,
                    items: _sections[_filterDivision]!,
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _filterSection = val;
                          _filterVillage = 'All Villages';
                        });
                      }
                    },
                  ),
                ),
                SizedBox(width: isWide ? 8 : 4),
                // Village
                Expanded(
                  child: _buildFilterDropdownItem(
                    label: 'Village',
                    value: _filterVillage,
                    items: _villages[_filterSection]!,
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _filterVillage = val;
                        });
                      }
                    },
                  ),
                ),
              ];

              return Row(children: dropdowns);
            },
          ),
          const SizedBox(height: 12),

          // Status horizontal chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['All', 'Pending', 'In Progress', 'Completed'].map((
                status,
              ) {
                final isSelected = _filterStatus == status;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _filterStatus = status;
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF795548)
                          : const Color(0xFFF0F4F1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isSelected
                            ? Colors.white
                            : AppConstants.textDarkNavy,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdownItem({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7F5),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: AppConstants.textDarkNavy,
          ),
          icon: const Icon(
            Icons.arrow_drop_down,
            size: 20,
            color: AppConstants.primaryGreenDark,
          ),
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item, overflow: TextOverflow.ellipsis),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildTaskListHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: const [
            Icon(
              Icons.assignment_turned_in_outlined,
              color: AppConstants.primaryGreenDark,
              size: 20,
            ),
            SizedBox(width: 6),
            Text(
              'ASSIGNED VISITS',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppConstants.textDarkNavy,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        Text(
          'Total - ${_filteredTasks.length}',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: AppConstants.textMutedGrey,
          ),
        ),
      ],
    );
  }

  Widget _buildTaskListBody() {
    final list = _filteredTasks;
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 40,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 12),
            const Text(
              'No visits match criteria',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppConstants.textDarkNavy,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Modify search or filters to see visits.',
              style: TextStyle(fontSize: 12, color: AppConstants.textMutedGrey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: list.length,
      padding: const EdgeInsets.only(bottom: 80),
      itemBuilder: (context, index) {
        final task = list[index];
        return _buildTaskCard(task);
      },
    );
  }

  Widget _buildTaskCard(ScoutTask task) {
    Color statusCol;
    Color statusBg;
    switch (task.status) {
      case 'Completed':
        statusCol = Colors.green.shade800;
        statusBg = Colors.green.shade50;
        break;
      case 'In Progress':
        statusCol = Colors.blue.shade800;
        statusBg = Colors.blue.shade50;
        break;
      default: // Pending
        statusCol = Colors.orange.shade900;
        statusBg = Colors.orange.shade50;
    }

    Color priorityCol;
    switch (task.priority) {
      case 'High':
        priorityCol = Colors.red.shade700;
        break;
      case 'Medium':
        priorityCol = Colors.orange.shade700;
        break;
      default:
        priorityCol = Colors.green.shade700;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.015),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Farmer & Status badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.farmerName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.textDarkNavy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${task.plotId} · ${task.acreage} Ac · ${task.village}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.textMutedGrey,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  task.status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: statusCol,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Row 2: Assignment Hierarchy Info
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FBF9),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade100),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.location_on,
                  size: 14,
                  color: AppConstants.primaryGreenDark,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${task.section} · ${task.division}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.textDarkNavy,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Row 3: Task category, Priority & Date
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.psychology_outlined,
                      size: 13,
                      color: AppConstants.primaryGreenDark,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      task.category,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.textDarkNavy,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: priorityCol.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  task.priority,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    color: priorityCol,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Task notes
          Text(
            task.notes,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade700,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Divider(height: 20),

          // Row 4: Assigned Scout, due date, actions
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: AppConstants.primaryGreenLight.withValues(
                      alpha: 0.2,
                    ),
                    child: Text(
                      task.assignedScout.substring(0, 1),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.primaryGreenDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.assignedScout,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.textDarkNavy,
                        ),
                      ),
                      Text(
                        'Due: ${task.dueDate.day}/${task.dueDate.month}/${task.dueDate.year}',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (task.status == 'Pending')
                ElevatedButton(
                  onPressed: () {
                    // Update status dynamically for demonstration
                    setState(() {
                      final idx = _tasks.indexOf(task);
                      _tasks[idx] = task.copyWith(status: 'In Progress');
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF795548),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Start Scout',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                )
              else if (task.status == 'In Progress')
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      final idx = _tasks.indexOf(task);
                      _tasks[idx] = task.copyWith(status: 'Completed');
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.primaryGreenDark,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Complete',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                )
              else
                OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.grey,
                    side: BorderSide(color: Colors.grey.shade300),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'View Report',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // Right column assignment form for Tablet layout
  Widget _buildAssignmentForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Division
        _buildFormDropdown(
          label: 'DIVISION',
          value: _formDivision,
          items: _divisions.sublist(1), // Exclude 'All'
          onChanged: (val) {
            if (val != null) {
              setState(() {
                _formDivision = val;
                _formSection = _sections[val]!.firstWhere(
                  (e) => e != 'All Sections',
                );
                final availableVils = _villages[_formSection]!;
                _formVillage = availableVils.firstWhere(
                  (e) => e != 'All Villages',
                );
                _updateFormSelectedPlot();
              });
            }
          },
        ),

        // Section
        _buildFormDropdown(
          label: 'SECTION',
          value: _formSection,
          items: _sections[_formDivision]!
              .where((e) => e != 'All Sections')
              .toList(),
          onChanged: (val) {
            if (val != null) {
              setState(() {
                _formSection = val;
                final availableVils = _villages[val]!;
                _formVillage = availableVils.firstWhere(
                  (e) => e != 'All Villages',
                );
                _updateFormSelectedPlot();
              });
            }
          },
        ),

        // Village
        _buildFormDropdown(
          label: 'VILLAGE',
          value: _formVillage,
          items: _villages[_formSection]!
              .where((e) => e != 'All Villages')
              .toList(),
          onChanged: (val) {
            if (val != null) {
              setState(() {
                _formVillage = val;
                _updateFormSelectedPlot();
              });
            }
          },
        ),

        // Plot Select
        _buildFormPlotDropdown(setState),

        // Scout Assign
        _buildFormDropdown(
          label: 'ASSIGN TO (FIELD SCOUT)',
          value: _formScout,
          items: _scouts,
          onChanged: (val) {
            if (val != null) {
              setState(() => _formScout = val);
            }
          },
        ),

        // Scouting Category
        _buildFormDropdown(
          label: 'SCOUTING CATEGORY',
          value: _formCategory,
          items: _categories,
          onChanged: (val) {
            if (val != null) {
              setState(() => _formCategory = val);
            }
          },
        ),

        // Priority and Due date row
        Row(
          children: [
            Expanded(
              child: _buildFormDropdown(
                label: 'PRIORITY',
                value: _formPriority,
                items: const ['Low', 'Medium', 'High'],
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _formPriority = val);
                  }
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'DUE DATE',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.textMutedGrey,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.calendar_month, size: 16),
                    label: Text(
                      '${_formDueDate.day}/${_formDueDate.month}/${_formDueDate.year}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      foregroundColor: AppConstants.textDarkNavy,
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () async {
                      final selected = await showDatePicker(
                        context: context,
                        initialDate: _formDueDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 30)),
                      );
                      if (selected != null) {
                        setState(() => _formDueDate = selected);
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Notes Input
        const Text(
          'SPECIAL INSTRUCTIONS / NOTES',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: AppConstants.textMutedGrey,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _notesController,
          maxLines: 2,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          decoration: InputDecoration(
            hintText: 'Describe anomalies, signs to check for...',
            contentPadding: const EdgeInsets.all(12),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(10),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                color: AppConstants.primaryGreenDark,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFormDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: AppConstants.textMutedGrey,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppConstants.textDarkNavy,
              ),
              items: items.map((String item) {
                return DropdownMenuItem<String>(value: item, child: Text(item));
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFormPlotDropdown(StateSetter setModalOrFormState) {
    final available = _plotsMaster
        .where((p) => p['village'] == _formVillage)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'SELECT LAND / PLOT',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: AppConstants.textMutedGrey,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<Map<String, dynamic>>(
              value: _formSelectedPlot,
              isExpanded: true,
              hint: const Text(
                'No plots in this village',
                style: TextStyle(fontSize: 14, color: Colors.red),
              ),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppConstants.textDarkNavy,
              ),
              items: available.map((Map<String, dynamic> plot) {
                return DropdownMenuItem<Map<String, dynamic>>(
                  value: plot,
                  child: Text(
                    '${plot['plotId']} (${plot['farmer']} - ${plot['acreage']} Ac)',
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setModalOrFormState(() {
                    _formSelectedPlot = val;
                  });
                  // Mirror state change to outer widget state
                  setState(() {
                    _formSelectedPlot = val;
                  });
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}
