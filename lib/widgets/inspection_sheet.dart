import 'package:eafind/theme/app_palette.dart';
import 'package:eafind/utility/region.dart';
import 'dart:convert';

import 'package:eafind/const/constant.dart';
import 'package:eafind/models/property_model.dart';
import 'package:eafind/screens/inspection_booking_screen.dart';
import 'package:eafind/theme/app_theme.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../models/user_model.dart';

// First step of booking an inspection: confirms the listing and agent, then
// opens the date picker (InspectionBookingScreen). Inspections are free, so
// there is nothing to pay.
class InspectionSheet extends StatefulWidget {
  final PropertyModel property;
  final UserModel userCustomer;
  const InspectionSheet(
      {Key? key, required this.property, required this.userCustomer})
      : super(key: key);

  @override
  State<InspectionSheet> createState() => _InspectionSheetState();
}

class _InspectionSheetState extends State<InspectionSheet> {
  bool _opening = false;
  UserModel? propertyOwner;

  static const _successGreen = Color(0xFF2E9E5B);

  @override
  void initState() {
    super.initState();
    try {
      propertyOwner =
          UserModel.fromDoc2(json.decode(widget.property.propertyOwner));
    } catch (e) {
      debugPrint('Could not read the property owner: $e');
    }
  }

  Future<void> _continue(BuildContext context) async {
    if (_opening) return;
    setState(() => _opening = true);
    await goTo(
      context,
      InspectionBookingScreen(
        property: widget.property,
        amount: 0,
        userCustomer: widget.userCustomer,
        transactionRef: 'free',
      ),
      false,
    );
    // Back from the booking screen: re-enable the button.
    if (mounted) setState(() => _opening = false);
  }

  String _price(num value) => formatPrice(value, state: widget.property.location);

  String get _agentName {
    final owner = propertyOwner;
    if (owner != null && owner.firstName.trim().isNotEmpty) {
      return '${owner.firstName} ${owner.lastName}'.trim();
    }
    return widget.property.userName;
  }

  String get _ownerRole => widget.property.userType.toLowerCase();

  @override
  Widget build(BuildContext context) {
    return kIsWeb ? _buildWeb(context) : _buildMobile(context);
  }

  Widget _buildMobile(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
        child: _content(context, showHandle: true),
      ),
    );
  }

  Widget _buildWeb(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: context.palette.paper,
            borderRadius: BorderRadius.circular(20),
            boxShadow: AppShadows.card,
          ),
          child: _content(context, showHandle: false),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, {required bool showHandle}) {
    final palette = context.palette;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showHandle) ...[
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: palette.inkMuted.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        _header(palette),
        const SizedBox(height: 18),
        _propertySummary(palette),
        const SizedBox(height: 12),
        _notice(palette),
        const SizedBox(height: 18),
        _continueButton(palette),
      ],
    );
  }

  Widget _header(AppPalette palette) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: palette.primaryFill.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.event_available_rounded,
              color: palette.accent, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Book an inspection',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: palette.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _agentName.trim().isEmpty
                    ? 'Schedule a visit with the $_ownerRole'
                    : 'With $_agentName · ${widget.property.userType}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, color: palette.inkSoft),
              ),
            ],
          ),
        ),
        InkWell(
          customBorder: const CircleBorder(),
          onTap: () => goBack(context),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: palette.card,
              shape: BoxShape.circle,
              border: Border.all(color: palette.border),
            ),
            child: Icon(Icons.close_rounded, size: 18, color: palette.ink),
          ),
        ),
      ],
    );
  }

  Widget _imageFallback(AppPalette palette) => Container(
        color: palette.tile,
        child: Icon(Icons.home_work_outlined, color: palette.inkMuted),
      );

  Widget _propertySummary(AppPalette palette) {
    final p = widget.property;
    final location = [p.community, p.city]
        .where((e) => e != null && e.toString().trim().isNotEmpty)
        .join(', ');
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 60,
              height: 60,
              child: p.images.isEmpty || p.isVideo == 1
                  ? _imageFallback(palette)
                  : Image.network(
                      p.images[0],
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _imageFallback(palette),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.title.isNotEmpty ? p.title : p.category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: palette.ink,
                  ),
                ),
                if (location.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Icon(Icons.location_on_rounded,
                          size: 13, color: palette.inkMuted),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              TextStyle(fontSize: 12, color: palette.inkSoft),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  '${_price(num.tryParse(p.amount.toString()) ?? 0)}${p.priceSuffix}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: palette.accent,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _notice(AppPalette palette) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _successGreen.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _successGreen.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.celebration_rounded, size: 18, color: _successGreen),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Inspections are free to book. Just pick a date that works '
              'for you and the $_ownerRole will confirm.',
              style:
                  TextStyle(fontSize: 12.5, height: 1.4, color: palette.ink),
            ),
          ),
        ],
      ),
    );
  }

  Widget _continueButton(AppPalette palette) {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: _opening ? null : () => _continue(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.primaryFill,
          disabledBackgroundColor: palette.primaryFill.withValues(alpha: 0.6),
          foregroundColor: Colors.white,
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: _opening
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2.4, color: Colors.white),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.calendar_month_rounded, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Continue to booking',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
      ),
    );
  }
}
