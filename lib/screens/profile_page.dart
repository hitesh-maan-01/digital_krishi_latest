// ignore_for_file: depend_on_referenced_packages, use_build_context_synchronously, library_private_types_in_public_api, curly_braces_in_flow_control_structures

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FarmerProfilePage extends StatefulWidget {
  const FarmerProfilePage({super.key});

  @override
  _FarmerProfilePageState createState() => _FarmerProfilePageState();
}

class _FarmerProfilePageState extends State<FarmerProfilePage> {
  final _formKey = GlobalKey<FormState>();
  bool isEditing = false;

  final supabase = Supabase.instance.client;

  String name = '';
  int? age;
  String gender = 'Male';
  String contactNumber = '';
  String location = '';
  String farmDetails = '';
  double? landholding = 0.0;
  String language = 'Malayalam';
  String farmingPractices = '';
  String devicePreference = 'Voice';
  List<String> subsidies = [];

  final List<String> genders = ['Male', 'Female', 'Other'];
  final List<String> languages = [
    'Malayalam',
    'English',
    'Hindi',
    'Tamil',
    'Kannada',
  ];
  final List<String> devicePrefs = ['Voice', 'Text'];

  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _contactController;
  late TextEditingController _locationController;
  late TextEditingController _farmDetailsController;
  late TextEditingController _landholdingController;
  late TextEditingController _farmingPracticesController;
  late TextEditingController _subsidyController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _ageController = TextEditingController();
    _contactController = TextEditingController();
    _locationController = TextEditingController();
    _farmDetailsController = TextEditingController();
    _landholdingController = TextEditingController();
    _farmingPracticesController = TextEditingController();
    _subsidyController = TextEditingController();
    _loadProfile();
  }

  String safeDropdown(List<String> options, String? value, String fallback) {
    if (value != null && options.contains(value)) return value;
    return fallback;
  }

  Future<void> _loadProfile() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null || user.emailConfirmedAt == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                user == null
                    ? 'No user logged in'
                    : 'Please verify your email to access profile',
              ),
            ),
          );
          // Sign out unverified user
          if (user != null && user.emailConfirmedAt == null) {
            await supabase.auth.signOut();
            Navigator.of(context).pushReplacementNamed('/login');
          }
        }
        return;
      }
      final response = await supabase
          .from('farmer_profiles')
          .select()
          .eq('user_id', user.id)
          .maybeSingle();

      if (response != null) {
        setState(() {
          name = response['name'] ?? '';
          age = response['age'];
          gender = safeDropdown(genders, response['gender'], genders.first);
          contactNumber = response['contact_number'] ?? '';
          location = response['location'] ?? '';

          String villageCity = response['village_city'] ?? '';
          String district = response['district'] ?? '';
          String stateValue = response['state'] ?? '';
          if (villageCity.isNotEmpty ||
              district.isNotEmpty ||
              stateValue.isNotEmpty) {
            location = '$villageCity, $district, $stateValue'.replaceAll(
              RegExp(r'^,\s*|,\s*$'),
              '',
            );
          }

          farmDetails = response['farm_details'] ?? '';
          landholding = response['landholding_acres']?.toDouble() ?? 0.0;
          language = safeDropdown(
            languages,
            response['language'],
            languages.first,
          );
          farmingPractices = response['farming_practices'] ?? '';
          devicePreference = safeDropdown(
            devicePrefs,
            response['device_preference'],
            devicePrefs.first,
          );

          _nameController.text = name;
          _ageController.text = age?.toString() ?? '';
          _contactController.text = contactNumber;
          _locationController.text = location;
          _farmDetailsController.text = farmDetails;
          _landholdingController.text = landholding?.toString() ?? '';
          _farmingPracticesController.text = farmingPractices;
        });

        await _loadSubsidies(response['id']);
      } else {
        await _createEmptyProfile(user.id);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading profile: $e')));
      }
    }
  }

  Future<void> _createEmptyProfile(String userId) async {
    try {
      await supabase.from('farmer_profiles').insert({
        'user_id': userId,
        'name': '',
        'language': 'Malayalam',
      });
      await _loadProfile();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error creating profile: $e')));
      }
    }
  }

  Future<void> _loadSubsidies(String profileId) async {
    try {
      final response = await supabase
          .from('subsidies')
          .select('scheme_name')
          .eq('farmer_profile_id', profileId);

      setState(() {
        subsidies = (response as List)
            .map((item) => item['scheme_name'] as String)
            .toList();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not load subsidies: $e')));
      }
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      List<String> locationParts = _locationController.text.trim().split(',');
      String villageCity = locationParts.isNotEmpty
          ? locationParts[0].trim()
          : '';
      String district = locationParts.length > 1 ? locationParts[1].trim() : '';
      String stateValue = locationParts.length > 2
          ? locationParts[2].trim()
          : '';

      await supabase
          .from('farmer_profiles')
          .update({
            'name': _nameController.text.trim(),
            'age': int.tryParse(_ageController.text.trim()),
            'gender': gender,
            'contact_number': _contactController.text.trim(),
            'location': _locationController.text.trim(),
            'village_city': villageCity,
            'district': district,
            'state': stateValue,
            'farm_details': _farmDetailsController.text.trim(),
            'landholding_acres':
                double.tryParse(_landholdingController.text.trim()) ?? 0.0,
            'language': language,
            'farming_practices': _farmingPracticesController.text.trim(),
            'device_preference': devicePreference,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('user_id', user.id);

      final profileResponse = await supabase
          .from('farmer_profiles')
          .select('id')
          .eq('user_id', user.id)
          .single();

      final profileId = profileResponse['id'];

      await supabase
          .from('subsidies')
          .delete()
          .eq('farmer_profile_id', profileId);

      if (subsidies.isNotEmpty) {
        final subsidyData = subsidies
            .map(
              (s) => {
                'farmer_profile_id': profileId,
                'scheme_name': s,
                'status': 'Pending',
              },
            )
            .toList();
        await supabase.from('subsidies').insert(subsidyData);
      }

      setState(() {
        name = _nameController.text.trim();
        age = int.tryParse(_ageController.text.trim());
        contactNumber = _contactController.text.trim();
        location = _locationController.text.trim();
        farmDetails = _farmDetailsController.text.trim();
        landholding =
            double.tryParse(_landholdingController.text.trim()) ?? 0.0;
        farmingPractices = _farmingPracticesController.text.trim();
        isEditing = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile saved successfully!'),
            backgroundColor: Color.fromARGB(255, 5, 150, 105),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error saving profile: $e')));
      }
    }
  }

  void _editSubsidy({int? index}) {
    if (index != null) {
      _subsidyController.text = subsidies[index];
    } else {
      _subsidyController.clear();
    }
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          index == null ? 'Add Subsidy/Scheme' : 'Edit Subsidy/Scheme',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: TextField(
          controller: _subsidyController,
          decoration: InputDecoration(
            hintText: 'Enter subsidy or scheme name',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color.fromARGB(255, 5, 150, 105),
                width: 2,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: Colors.grey[600]),
            ),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 5, 150, 105),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Save',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
            onPressed: () async {
              final text = _subsidyController.text.trim();
              if (text.isNotEmpty) {
                setState(() {
                  if (index == null) {
                    subsidies.add(text);
                  } else {
                    subsidies[index] = text;
                  }
                });
                await _saveProfile();
                if (mounted) Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }

  void _removeSubsidy(int index) async {
    setState(() => subsidies.removeAt(index));
    await _saveProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _contactController.dispose();
    _locationController.dispose();
    _farmDetailsController.dispose();
    _landholdingController.dispose();
    _farmingPracticesController.dispose();
    _subsidyController.dispose();
    super.dispose();
  }

  Widget _profileCard({
    required String title,
    required Widget child,
    IconData? icon,
  }) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(
                        255,
                        5,
                        150,
                        105,
                      ).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      icon,
                      color: const Color.fromARGB(255, 5, 150, 105),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final darkGreen = const Color.fromARGB(255, 5, 150, 105);
    final lightBg = const Color.fromARGB(255, 247, 250, 252);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Farmer Profile',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: darkGreen,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              isEditing ? Icons.check : Icons.edit,
              color: Colors.white,
            ),
            tooltip: isEditing ? 'Save' : 'Edit',
            onPressed: () async {
              if (isEditing) {
                await _saveProfile();
              } else {
                setState(() => isEditing = true);
              }
            },
          ),
        ],
      ),
      backgroundColor: lightBg,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: darkGreen,
                      child: Text(
                        (name.isNotEmpty ? name[0].toUpperCase() : 'F'),
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      name.isNotEmpty ? name : 'Your Name',
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            location.isNotEmpty ? location : 'Your Location',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                    if (landholding != null && landholding! > 0) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: darkGreen.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '🌾 $landholding acres',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: darkGreen,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _profileCard(
                title: "Personal & Contact",
                icon: Icons.person_outline,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'Name',
                        labelStyle: GoogleFonts.poppins(),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: darkGreen, width: 2),
                        ),
                      ),
                      enabled: isEditing,
                      validator: (val) => val == null || val.isEmpty
                          ? 'Please enter name'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _ageController,
                            decoration: InputDecoration(
                              labelText: 'Age',
                              labelStyle: GoogleFonts.poppins(),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: darkGreen,
                                  width: 2,
                                ),
                              ),
                            ),
                            enabled: isEditing,
                            keyboardType: TextInputType.number,
                            validator: (val) {
                              if (isEditing) {
                                if (val == null || val.isEmpty) {
                                  return 'Enter age';
                                }
                                if (int.tryParse(val) == null)
                                  return 'Valid number';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            decoration: InputDecoration(
                              labelText: 'Gender',
                              labelStyle: GoogleFonts.poppins(),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: darkGreen,
                                  width: 2,
                                ),
                              ),
                            ),
                            value: gender,
                            items: genders
                                .map(
                                  (g) => DropdownMenuItem(
                                    value: g,
                                    child: Text(
                                      g,
                                      style: GoogleFonts.poppins(),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: isEditing
                                ? (val) =>
                                      setState(() => gender = val ?? gender)
                                : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _contactController,
                      decoration: InputDecoration(
                        labelText: 'Contact Number',
                        labelStyle: GoogleFonts.poppins(),
                        prefixIcon: Icon(Icons.phone, color: darkGreen),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: darkGreen, width: 2),
                        ),
                      ),
                      enabled: isEditing,
                      keyboardType: TextInputType.phone,
                      validator: (val) =>
                          isEditing && (val == null || val.isEmpty)
                          ? 'Please enter contact number'
                          : null,
                    ),
                  ],
                ),
              ),
              _profileCard(
                title: "Farm & Location",
                icon: Icons.agriculture,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _landholdingController,
                      decoration: InputDecoration(
                        labelText: 'Landholding (Acres)',
                        labelStyle: GoogleFonts.poppins(),
                        prefixIcon: Icon(Icons.landscape, color: darkGreen),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: darkGreen, width: 2),
                        ),
                      ),
                      enabled: isEditing,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (val) {
                        if (isEditing && val != null && val.isNotEmpty) {
                          if (double.tryParse(val) == null)
                            return 'Enter valid number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _farmDetailsController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: 'Farm Details (Soil Type, Crops)',
                        labelStyle: GoogleFonts.poppins(),
                        hintText: 'e.g. Loamy soil, Banana & Coconut',
                        hintStyle: GoogleFonts.poppins(fontSize: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: darkGreen, width: 2),
                        ),
                      ),
                      enabled: isEditing,
                      validator: (val) =>
                          isEditing && (val == null || val.isEmpty)
                          ? 'Please enter farm details'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _locationController,
                      decoration: InputDecoration(
                        labelText: 'Village/City, District, State',
                        labelStyle: GoogleFonts.poppins(),
                        prefixIcon: Icon(Icons.location_city, color: darkGreen),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: darkGreen, width: 2),
                        ),
                      ),
                      enabled: isEditing,
                      validator: (val) =>
                          isEditing && (val == null || val.isEmpty)
                          ? 'Please enter location'
                          : null,
                    ),
                  ],
                ),
              ),
              _profileCard(
                title: "Preferences",
                icon: Icons.settings_suggest,
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: 'Preferred Language',
                        labelStyle: GoogleFonts.poppins(),
                        prefixIcon: Icon(Icons.language, color: darkGreen),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: darkGreen, width: 2),
                        ),
                      ),
                      value: language,
                      items: languages
                          .map(
                            (g) => DropdownMenuItem(
                              value: g,
                              child: Text(g, style: GoogleFonts.poppins()),
                            ),
                          )
                          .toList(),
                      onChanged: isEditing
                          ? (val) => setState(() => language = val ?? language)
                          : null,
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: 'Communication Mode',
                        labelStyle: GoogleFonts.poppins(),
                        prefixIcon: Icon(
                          Icons.chat_bubble_outline,
                          color: darkGreen,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: darkGreen, width: 2),
                        ),
                      ),
                      value: devicePreference,
                      items: devicePrefs
                          .map(
                            (g) => DropdownMenuItem(
                              value: g,
                              child: Text(g, style: GoogleFonts.poppins()),
                            ),
                          )
                          .toList(),
                      onChanged: isEditing
                          ? (val) => setState(
                              () => devicePreference = val ?? devicePreference,
                            )
                          : null,
                    ),
                  ],
                ),
              ),
              _profileCard(
                title: "Farming Practices",
                icon: Icons.eco,
                child: TextFormField(
                  controller: _farmingPracticesController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Farming Practices & History',
                    labelStyle: GoogleFonts.poppins(),
                    hintText: 'e.g. Organic farming, Drip irrigation',
                    hintStyle: GoogleFonts.poppins(fontSize: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: darkGreen, width: 2),
                    ),
                  ),
                  enabled: isEditing,
                  validator: (val) => isEditing && (val == null || val.isEmpty)
                      ? 'Please enter farming practices'
                      : null,
                ),
              ),
              _profileCard(
                title: "Schemes & Subsidies",
                icon: Icons.card_giftcard,
                child: Column(
                  children: [
                    if (subsidies.isEmpty && !isEditing)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            'No subsidies added yet',
                            style: GoogleFonts.poppins(
                              color: Colors.grey[500],
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: subsidies.length,
                      itemBuilder: (context, index) {
                        final s = subsidies[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: darkGreen.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: darkGreen.withValues(alpha: 0.2),
                            ),
                          ),
                          child: ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: darkGreen.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.stars,
                                color: darkGreen,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              s,
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            trailing: isEditing
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.edit,
                                          color: Color.fromARGB(
                                            255,
                                            5,
                                            150,
                                            105,
                                          ),
                                          size: 20,
                                        ),
                                        onPressed: () =>
                                            _editSubsidy(index: index),
                                        tooltip: 'Edit',
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete,
                                          color: Colors.red,
                                          size: 20,
                                        ),
                                        onPressed: () => _removeSubsidy(index),
                                        tooltip: 'Remove',
                                      ),
                                    ],
                                  )
                                : null,
                          ),
                        );
                      },
                    ),
                    if (isEditing)
                      Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.add, color: Colors.white),
                            label: Text(
                              'Add Scheme',
                              style: GoogleFonts.poppins(color: Colors.white),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: darkGreen,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            ),
                            onPressed: () => _editSubsidy(),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
