import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:turf_time/models/turf_model.dart';
import 'package:turf_time/providers/auth_provider.dart';
import 'package:turf_time/services/turf_service.dart';
import 'package:turf_time/services/cloudinary_service.dart';

class AddTurfScreen extends StatefulWidget {
  final TurfModel? turf;
  const AddTurfScreen({super.key, this.turf});

  @override
  State<AddTurfScreen> createState() => _AddTurfScreenState();
}

class _AddTurfScreenState extends State<AddTurfScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _addressController = TextEditingController();
  final _priceController = TextEditingController();

  final CloudinaryService _cloudinaryService = CloudinaryService();

  final List<String> _allFacilities = [
    'Parking',
    'Washroom',
    'Flood Light',
    'Changing Room',
    'Gallery',
    'Drinking Water',
  ];

  final List<String> _selectedFacilities = [];
  final List<String> _imageUrls = [];

  late List<String> _timeOptions;
  String? _selectedOpenTime;
  String? _selectedCloseTime;

  bool _uploadingImage = false;
  bool get _isEditMode => widget.turf != null;

  @override
  void initState() {
    super.initState();

    _timeOptions = _generateTimeOptions();

    if (_isEditMode) {
      final turf = widget.turf!;
      _nameController.text = turf.name;
      _descriptionController.text = turf.description;
      _locationController.text = turf.location;
      _addressController.text = turf.address;
      _priceController.text = turf.pricePerHour.toString();

      _selectedOpenTime = turf.openTime;
      _selectedCloseTime = turf.closeTime;

      _selectedFacilities.addAll(turf.facilities);
      _imageUrls.addAll(turf.images);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _addressController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  // 🔹 Time options (6 AM → 12 AM)
  List<String> _generateTimeOptions() {
    final List<String> times = [];
    for (int hour = 6; hour <= 24; hour++) {
      final int displayHour =
      hour == 24 ? 12 : hour > 12 ? hour - 12 : hour;
      final String period =
      hour >= 12 && hour != 24 ? 'PM' : 'AM';

      times.add('${displayHour.toString().padLeft(2, '0')}:00 $period');
    }
    return times;
  }

  // 🔹 Pick image & upload to Cloudinary
  Future<void> _pickAndUploadImage() async {
    final image = await _cloudinaryService.pickImage();
    if (image == null) return;

    setState(() => _uploadingImage = true);

    final imageUrl = await _cloudinaryService.uploadImage(image);

    if (imageUrl != null) {
      setState(() => _imageUrls.add(imageUrl));
    }

    setState(() => _uploadingImage = false);
  }

  // 🔹 Submit Turf
  Future<void> _submitTurf() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final user = auth.currentUser;
    if (user == null) return;

    final turfModel = TurfModel(
      turfId: widget.turf?.turfId ?? '',
      ownerId: user.userId,
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      location: _locationController.text.trim(),
      address: _addressController.text.trim(),
      images: _imageUrls,
      pricePerHour: double.parse(_priceController.text.trim()),
      facilities: _selectedFacilities,
      rating: widget.turf?.rating ?? 0,
      totalReviews: widget.turf?.totalReviews ?? 0,
      isActive: widget.turf?.isActive ?? true,
      createdAt: widget.turf?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
      openTime: _selectedOpenTime!,
      closeTime: _selectedCloseTime!,
    );

    try {
      if (_isEditMode) {
        await TurfService().updateTurf(turfModel);
      } else {
        await TurfService().addTurf(turfModel);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Turf ${_isEditMode ? 'updated' : 'added'} successfully',
          ),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Turf' : 'Add Turf'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _field(_nameController, 'Turf Name'),
              _field(_descriptionController, 'Description'),
              _field(_locationController, 'Location'),
              _field(_addressController, 'Address'),
              _field(
                _priceController,
                'Price per Hour',
                keyboard: TextInputType.number,
              ),

              const SizedBox(height: 16),
              const Text('Open Time'),
              DropdownButtonFormField<String>(
                value: _selectedOpenTime,
                items: _timeOptions
                    .map(
                      (time) => DropdownMenuItem(
                    value: time,
                    child: Text(time),
                  ),
                )
                    .toList(),
                onChanged: (value) =>
                    setState(() => _selectedOpenTime = value),
                validator: (value) =>
                value == null ? 'Select open time' : null,
              ),

              const SizedBox(height: 16),
              const Text('Close Time'),
              DropdownButtonFormField<String>(
                value: _selectedCloseTime,
                items: _timeOptions
                    .map(
                      (time) => DropdownMenuItem(
                    value: time,
                    child: Text(time),
                  ),
                )
                    .toList(),
                onChanged: (value) =>
                    setState(() => _selectedCloseTime = value),
                validator: (value) =>
                value == null ? 'Select close time' : null,
              ),

              const SizedBox(height: 16),
              const Text(
                'Facilities',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              ..._allFacilities.map(
                    (facility) => CheckboxListTile(
                  title: Text(facility),
                  value: _selectedFacilities.contains(facility),
                  onChanged: (checked) {
                    setState(() {
                      checked == true
                          ? _selectedFacilities.add(facility)
                          : _selectedFacilities.remove(facility);
                    });
                  },
                ),
              ),

              const SizedBox(height: 16),
              const Text(
                'Turf Images',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                onPressed: _uploadingImage ? null : _pickAndUploadImage,
                icon: const Icon(Icons.photo_library),
                label:
                Text(_uploadingImage ? 'Uploading...' : 'Add Image'),
              ),

              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _imageUrls.map((url) {
                  return Stack(
                    alignment: Alignment.topRight,
                    children: [
                      Image.network(
                        url,
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      ),
                      IconButton(
                        icon:
                        const Icon(Icons.close, color: Colors.red),
                        onPressed: () {
                          setState(() => _imageUrls.remove(url));
                        },
                      ),
                    ],
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _submitTurf,
                child:
                Text(_isEditMode ? 'Update Turf' : 'Add Turf'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
      TextEditingController controller,
      String label, {
        TextInputType keyboard = TextInputType.text,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) =>
        value == null || value.isEmpty ? 'Required' : null,
      ),
    );
  }
}
