import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:turf_time/models/booking_model.dart';
import 'package:turf_time/models/turf_model.dart';
import 'package:turf_time/models/dynamic_pricing_model.dart';
import 'package:turf_time/providers/auth_provider.dart';
import 'package:turf_time/services/booking_service.dart';
import 'package:turf_time/services/ml_pricing_service.dart';

class TurfBookingScreen extends StatefulWidget {
  final TurfModel turf;
  const TurfBookingScreen({super.key, required this.turf});

  @override
  State<TurfBookingScreen> createState() => _TurfBookingScreenState();
}

class _TurfBookingScreenState extends State<TurfBookingScreen> {
  DateTime selectedDate = DateTime.now();
  final Set<String> selectedSlots = {}; // 📝 Support multiple slots
  bool isLoading = false;
  
  // ML Dynamic Pricing
  final MLPricingService mlPricingService = MLPricingService();
  final Map<String, DynamicPricingModel> slotPricing = {}; // Cache pricing per slot
  bool isPricingLoading = false;

  final BookingService bookingService = BookingService();

  // 📅 DATE PICKER
  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
        selectedSlots.clear(); // Clear selections on date change
        slotPricing.clear(); // Clear pricing cache
      });
      
      // Load dynamic pricing for new date
      _loadDynamicPricing();
    }
  }
  
  // 🤖 LOAD DYNAMIC PRICING FOR ALL SLOTS
  Future<void> _loadDynamicPricing() async {
    setState(() => isPricingLoading = true);
    
    final slots = generateSlots();
    
    for (final slot in slots) {
      // Parse slot time
      final parsedTime = DateFormat('h:mm a').parse(slot);
      final hourOfDay = parsedTime.hour;
      
      // Get dynamic pricing
      final pricing = await mlPricingService.getPricingForSlot(
        turfId: widget.turf.turfId,
        date: selectedDate,
        hourOfDay: hourOfDay,
        basePrice: widget.turf.pricePerHour,
      );
      
      if (pricing != null) {
        slotPricing[slot] = pricing;
      }
    }
    
    if (mounted) {
      setState(() => isPricingLoading = false);
    }
  }
  
  @override
  void initState() {
    super.initState();
    // Load pricing on initial load
    _loadDynamicPricing();
  }

  // ⏱️ SLOT GENERATOR (AM/PM SAFE)
  List<String> generateSlots() {
    final slots = <String>[];

    int openHour = DateFormat('hh:mm a').parse(widget.turf.openTime).hour;
    int closeHour = DateFormat('hh:mm a').parse(widget.turf.closeTime).hour;

    // night close handle (e.g. 6 AM → 10 PM)
    if (closeHour <= openHour) {
      closeHour += 24;
    }

    for (int h = openHour; h < closeHour; h++) {
      final hour = h % 24;
      // Convert to 12-hour format with AM/PM
      final time = DateTime(2000, 1, 1, hour, 0);
      slots.add(DateFormat('h:mm a').format(time));
    }

    return slots;
  }

  // 🔑 GENERATE ID HELPER (Consistent ID generation)
  String _getSlotId(String slotTime) {
    // Convert 12-hour format (e.g., "2:00 PM") to 24-hour format (e.g., "14:00")
    // for consistent slot ID generation
    final parsedTime = DateFormat('h:mm a').parse(slotTime);
    final normalizedTime = DateFormat('HH:mm').format(parsedTime);
    return '${widget.turf.turfId}_${DateFormat('yyyyMMdd').format(selectedDate)}_$normalizedTime';
  }

  // 🖱️ TOGGLE SLOT SELECTION
  void toggleSlot(String slot) {
    setState(() {
      if (selectedSlots.contains(slot)) {
        selectedSlots.remove(slot);
      } else {
        if (selectedSlots.length >= 5) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Maximum 5 slots allowed')),
          );
          return;
        }
        selectedSlots.add(slot);
      }
    });
  }

  // ✅ CONFIRM BATCH BOOKING
  Future<void> confirmBooking(Set<String> alreadyBookedIds) async {
    if (selectedSlots.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one slot')),
      );
      return;
    }

    // Double check availability
    for (final slot in selectedSlots) {
      if (alreadyBookedIds.contains(_getSlotId(slot))) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Slot $slot is already booked')),
        );
        return;
      }
    }

    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (user == null) return;

    setState(() => isLoading = true);

    try {
      final List<BookingModel> bookingsToCreate = [];

      // Create models for each selected slot
      for (final slot in selectedSlots) {
        // Parse 12-hour format (e.g., "2:00 PM")
        final parsedTime = DateFormat('h:mm a').parse(slot);
        final startTime = DateTime(
          selectedDate.year,
          selectedDate.month,
          selectedDate.day,
          parsedTime.hour,
          parsedTime.minute,
        );
        final endTime = startTime.add(const Duration(hours: 1));
        final slotId = _getSlotId(slot);
        
        // Get dynamic pricing for this slot
        final pricing = slotPricing[slot];
        final actualPrice = pricing?.dynamicPrice ?? widget.turf.pricePerHour;
        final originalPrice = pricing != null ? widget.turf.pricePerHour : null;
        final discountApplied = pricing?.discountPercentage;
        final bookingProbability = pricing?.bookingProbability;

        // Generate QR Data (Pre-generation)
        final qrData = {
          'turfName': widget.turf.name,
          'userName': user.name,
          'date': selectedDate.toIso8601String(),
          'startTime': startTime.toIso8601String(),
          'endTime': endTime.toIso8601String(),
          'price': actualPrice,
        };
        final qrCode = await bookingService.generateQRCode(qrData);

        bookingsToCreate.add(BookingModel(
          bookingId: '', // Set by service
          turfId: widget.turf.turfId,
          ownerId: widget.turf.ownerId,
          userId: user.userId,
          slotId: slotId,
          turfName: widget.turf.name,
          userName: user.name,
          userEmail: user.email,
          date: selectedDate,
          startTime: startTime,
          endTime: endTime,
          totalPrice: actualPrice,
          status: 'confirmed',
          paymentId: '',
          paymentStatus: 'pending',
          qrCode: qrCode,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          originalPrice: originalPrice,
          discountApplied: discountApplied,
          bookingProbability: bookingProbability,
        ));
      }

      // 🚀 Send Batch
      await bookingService.createBatchBookings(bookingsToCreate);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${bookingsToCreate.length} slots booked successfully!')),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())), // Show specific error from service
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final availableTimeSlots = generateSlots();

    return Scaffold(
      appBar: AppBar(title: Text('Book ${widget.turf.name}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 📅 DATE PICKER UI
            const Text(
              'Select Date',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: pickDate,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(DateFormat('dd MMM yyyy').format(selectedDate)),
                    const Icon(Icons.calendar_today),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ⏱️ SLOT SELECTION UI
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Select Slots',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${selectedSlots.length}/5 Selected',
                  style: TextStyle(
                    color: selectedSlots.length == 5 ? Colors.red : Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Expanded(
              child: StreamBuilder<List<BookingModel>>(
                stream: bookingService.getBookingForTurfByDate(
                  widget.turf.turfId,
                  selectedDate,
                ),
                builder: (context, snapshot) {
                  // Debug logging
                  if (snapshot.hasData) {
                    print('📊 Bookings received: ${snapshot.data!.length}');
                    for (var booking in snapshot.data!) {
                      print('  - SlotID: ${booking.slotId}, Status: ${booking.status}');
                    }
                  } else if (snapshot.hasError) {
                    print('❌ Error loading bookings: ${snapshot.error}');
                  } else {
                    print('⏳ Loading bookings...');
                  }

                  // 🛡️ ROBUST AVAILABILITY CHECK (Using IDs, not Timezone math)
                  final bookedIds = snapshot.data
                      ?.where((b) => b.status == 'confirmed')
                      .map((b) => b.slotId)
                      .toSet() ??
                      {};

                  print('🔒 Booked slot IDs: $bookedIds');

                  return SingleChildScrollView(
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: availableTimeSlots.map((slot) {
                        final slotId = _getSlotId(slot);
                        final isBooked = bookedIds.contains(slotId);
                        final isSelected = selectedSlots.contains(slot);
                        final pricing = slotPricing[slot];

                        // Debug each slot
                        print('🎰 Slot: $slot → ID: $slotId → Booked: $isBooked');

                        return GestureDetector(
                          onTap: isBooked ? null : () => toggleSlot(slot),
                          child: Opacity(
                            opacity: isBooked ? 0.5 : 1.0, // 👻 Faded if booked
                            child: Container(
                              width: 100,
                              height: 85,
                              decoration: BoxDecoration(
                                color: isBooked
                                    ? Colors.grey.shade300
                                    : isSelected
                                    ? Colors.green
                                    : Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: isSelected
                                    ? Border.all(color: Colors.green.shade700, width: 2)
                                    : null,
                              ),
                              child: Stack(
                                children: [
                                  // Main content
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        // Time
                                        Text(
                                          slot,
                                          style: TextStyle(
                                            color: isBooked
                                                ? Colors.grey.shade600
                                                : isSelected
                                                ? Colors.white
                                                : Colors.black87,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        
                                        // Dynamic Price
                                        if (pricing != null) ...[
                                          if (pricing.hasDiscount) ...[
                                            // Original price (strikethrough)
                                            Text(
                                              '৳${pricing.displayBasePrice}',
                                              style: TextStyle(
                                                color: isSelected ? Colors.white70 : Colors.grey.shade600,
                                                fontSize: 10,
                                                decoration: TextDecoration.lineThrough,
                                              ),
                                            ),
                                            // Discounted price
                                            Text(
                                              '৳${pricing.displayPrice}',
                                              style: TextStyle(
                                                color: isSelected ? Colors.white : Colors.green.shade700,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ] else ...[
                                            // Base price
                                            Text(
                                              '৳${pricing.displayPrice}',
                                              style: TextStyle(
                                                color: isBooked
                                                    ? Colors.grey.shade600
                                                    : isSelected
                                                    ? Colors.white
                                                    : Colors.black87,
                                                fontWeight: FontWeight.w500,
                                                fontSize: 11,
                                              ),
                                            ),
                                          ],
                                        ] else ...[
                                          // Fallback to base price
                                          Text(
                                            '৳${widget.turf.pricePerHour.toInt()}',
                                            style: TextStyle(
                                              color: isBooked
                                                  ? Colors.grey.shade600
                                                  : isSelected
                                                  ? Colors.white
                                                  : Colors.black87,
                                              fontWeight: FontWeight.w500,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  
                                  // Discount badge
                                  if (pricing != null && pricing.hasDiscount && !isBooked)
                                    Positioned(
                                      top: 2,
                                      right: 2,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: isSelected ? Colors.white : Colors.red,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          '${pricing.discountPercentage}%',
                                          style: TextStyle(
                                            color: isSelected ? Colors.red : Colors.white,
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // 🔘 CONFIRM BUTTON
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: StreamBuilder<List<BookingModel>>(
          stream: bookingService.getBookingForTurfByDate(
              widget.turf.turfId, selectedDate),
          builder: (context, snapshot) {
            final bookedIds = snapshot.data
                ?.where((b) => b.status == 'confirmed')
                .map((b) => b.slotId)
                .toSet() ??
                {};

            // Calculate total cost using dynamic pricing
            double totalCost = 0;
            for (final slot in selectedSlots) {
              final pricing = slotPricing[slot];
              totalCost += pricing?.dynamicPrice ?? widget.turf.pricePerHour;
            }

            return ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () => confirmBooking(bookedIds),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                backgroundColor: isLoading ? Colors.grey : Colors.blue,
              ),
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(
                'Confirm Booking ${totalCost > 0 ? '৳${totalCost.toInt()}' : ''}',
                style: const TextStyle(fontSize: 16, color: Colors.white),
              ),
            );
          },
        ),
      ),
    );
  }
}


