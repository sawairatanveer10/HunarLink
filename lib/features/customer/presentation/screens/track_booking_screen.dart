import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hunarlink/core/constants/app_colors.dart';
import 'package:hunarlink/features/customer/data/models/booking_model.dart';
import 'package:hunarlink/features/customer/data/repositories/booking_repository.dart';

class TrackBookingScreen extends ConsumerWidget {
  final String bookingId;
  const TrackBookingScreen({super.key, required this.bookingId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stream = ref.watch(bookingRepositoryProvider)
        .watchBooking(bookingId);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: AppColors.textDark),
          onPressed: () => context.go('/home'),
        ),
        title: const Text('Track Booking',
            style: TextStyle(
                color: AppColors.textDark,
                fontSize: 18,
                fontWeight: FontWeight.w600)),
      ),
      body: StreamBuilder<BookingModel?>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          final booking = snapshot.data;
          if (booking == null) {
            return const Center(child: Text('Booking not found'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status card
                _StatusCard(booking: booking),
                const SizedBox(height: 16),

                // Timeline
                _Timeline(status: booking.status),
                const SizedBox(height: 16),

                // Booking details
                _DetailsCard(booking: booking),
                const SizedBox(height: 16),

                // Cancel button — only if pending
                if (booking.status == BookingStatus.pending)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await ref
                            .read(bookingRepositoryProvider)
                            .cancelBooking(bookingId);
                        if (context.mounted) context.go('/home');
                      },
                      icon: const Icon(Icons.cancel_outlined),
                      label: const Text('Cancel Booking'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.danger,
                        side: const BorderSide(color: AppColors.danger),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final BookingModel booking;
  const _StatusCard({required this.booking});

  Color get _color {
    switch (booking.status) {
      case BookingStatus.accepted: return AppColors.success;
      case BookingStatus.declined: return AppColors.danger;
      case BookingStatus.completed: return AppColors.primary;
      case BookingStatus.cancelled: return AppColors.danger;
      default: return AppColors.warning;
    }
  }

  IconData get _icon {
    switch (booking.status) {
      case BookingStatus.accepted: return Icons.check_circle_rounded;
      case BookingStatus.declined: return Icons.cancel_rounded;
      case BookingStatus.completed: return Icons.verified_rounded;
      case BookingStatus.cancelled: return Icons.block_rounded;
      default: return Icons.schedule_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: _color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(_icon, color: _color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.statusLabel,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  booking.category,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  final BookingStatus status;
  const _Timeline({required this.status});

  @override
  Widget build(BuildContext context) {
    final steps = [
      _Step('Booking Placed', Icons.receipt_rounded,
          true),
      _Step('Worker Notified', Icons.notifications_rounded,
          status != BookingStatus.pending),
      _Step('Accepted', Icons.handshake_rounded,
          status == BookingStatus.accepted ||
              status == BookingStatus.completed),
      _Step('Completed', Icons.verified_rounded,
          status == BookingStatus.completed),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Booking Progress',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 16),
          ...steps.asMap().entries.map((e) {
            final i = e.key;
            final step = e.value;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: step.done
                            ? AppColors.primary
                            : AppColors.border,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(step.icon,
                          color: step.done
                              ? Colors.white
                              : AppColors.textLight,
                          size: 16),
                    ),
                    if (i < steps.length - 1)
                      Container(
                        width: 2,
                        height: 28,
                        color: step.done
                            ? AppColors.primary
                            : AppColors.border,
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    step.label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: step.done
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: step.done
                          ? AppColors.textDark
                          : AppColors.textLight,
                    ),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _Step {
  final String label;
  final IconData icon;
  final bool done;
  const _Step(this.label, this.icon, this.done);
}

class _DetailsCard extends StatelessWidget {
  final BookingModel booking;
  const _DetailsCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Booking Details',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 12),
          _DetailRow(Icons.person_rounded, 'Worker', booking.workerName),
          _DetailRow(Icons.build_rounded, 'Service', booking.category),
          _DetailRow(Icons.location_on_rounded, 'Address', booking.address),
          _DetailRow(Icons.notes_rounded, 'Problem', booking.description),
          _DetailRow(
            Icons.calendar_today_rounded,
            'Scheduled',
            '${booking.scheduledAt.day}/${booking.scheduledAt.month}/${booking.scheduledAt.year}  ${booking.scheduledAt.hour}:${booking.scheduledAt.minute.toString().padLeft(2, '0')}',
          ),
          if (booking.status == BookingStatus.completed)
            _DetailRow(Icons.payments_rounded, 'Amount Paid',
                'PKR ${booking.earning.toStringAsFixed(0)}'),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _DetailRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 10),
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}