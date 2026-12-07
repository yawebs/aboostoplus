import 'package:eafind/theme/app_palette.dart';
import 'package:eafind/const/constant.dart';
import 'package:eafind/providers/refresh_deal_provider.dart';
import 'package:eafind/providers/usermodel_provider.dart';
import 'package:eafind/screens/agents/user_account.dart';
import 'package:eafind/screens/notification_view.dart';
import 'package:eafind/screens/users/edit_profile.dart';
import 'package:eafind/screens/verification/agent_verification_screen.dart';
import 'package:eafind/widgets/verified_badge.dart';
import 'package:eafind/upload_forms/house_upload.dart';
import 'package:eafind/widgets/app_drawer.dart';

import 'package:eafind/services/providers/theme_mode_provider.dart';
import 'package:eafind/theme/app_theme.dart';
import 'package:eafind/widgets/deals_widget.dart';
import 'package:eafind/widgets/shared_widgets.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:provider/provider.dart';

import '../../models/user_model.dart';
import '../../services/db_services.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({Key? key}) : super(key: key);

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  UserModel? onlineUser;
  var userDeals = [];
  bool isLoading = false;
  getUser() async {
    UserModel? user =
        Provider.of<UsermodelProvider>(context, listen: false).getUserModel();

    setState(() {
      onlineUser = user;
    });
  }

  getDealsOnly() async {
    setState(() {
      isLoading = true;
    });
    try {
      var data = [];
      if (onlineUser!.userType == 'User') {
        data = await DbServices.getCustomerDeals(onlineUser!.id);
      } else {
        data = await DbServices.getAgentDeals(onlineUser!.id);
      }
      // The widget may have been disposed (e.g. the user navigated away)
      // while that network request was in flight.
      if (!mounted) return;

      if (data.isNotEmpty) {
        setState(() {
          userDeals = data;
          isLoading = false;
        });
      }
      setState(() {
        isLoading = false;
      });
    } catch (e) {
      debugPrint(e.toString());
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
      showErrorSnackbar('Could not load your inspections', context);
    }
  }

  loadInspections() async {
    setState(() {
      isLoading = true;
    });
    try {
      var data = [];
      if (onlineUser == null) return;
      data = await DbServices.getAgentDeals(onlineUser!.id);
      // The widget may have been disposed (e.g. the user navigated away)
      // while that network request was in flight.
      if (!mounted) return;

      setState(() {
        if (data.isNotEmpty) userDeals = data;
        isLoading = false;
      });
    } catch (e) {
      debugPrint(e.toString());
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
      showErrorSnackbar('Could not load your inspections', context);
    }
  }
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getUser();
    loadInspections();
  }

  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies
    super.didChangeDependencies();
    bool shouldRefresh = Provider.of<RefreshDealProvider>(context).getState();
    if (shouldRefresh == true) {
      getDealsOnly();
      Provider.of<RefreshDealProvider>(context, listen: false)
          .changeStateWithoutNotif(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return kIsWeb ? _buildWeb(context) : _buildMobile(context);
  }

  Widget _buildMobile(BuildContext context) {
    return Theme(
      data: AppTheme.of(context),
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: context.palette.surface,
        drawer: onlineUser == null
            ? null
            : AppDrawer(
                sKey: _scaffoldKey,
                onlineUser: onlineUser!,
              ),
        body: ListView(
          // The home shell's floating navbar overlaps the body (extendBody),
          // and reports its height as the bottom padding - keep the last
          // inspection card scrollable clear of it.
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).padding.bottom + 16),
          children: [
            _heroSection(context),
            if (onlineUser != null) ...[
              const SizedBox(height: 22),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quick actions',
                      style: TextStyle(
                          fontFamily: 'Fraunces',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: context.palette.textDark),
                    ),
                    const SizedBox(height: 14),
                    _quickActionsRow(context),
                  ],
                ),
              ),
              const SizedBox(height: 30),
            ] else
              const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Inspections',
                        style: TextStyle(
                            fontFamily: 'Fraunces',
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: context.palette.textDark),
                      ),
                      if (onlineUser != null && !isLoading) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: context.palette.primaryFill.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${userDeals.length}',
                            style: TextStyle(
                                color: context.palette.accent,
                                fontSize: 11,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  (onlineUser == null || isLoading)
                      ? Padding(
                          padding: const EdgeInsets.all(24),
                          child: Center(
                              child: CircularProgressIndicator(
                                  color: context.palette.accent)),
                        )
                      : userDeals.isEmpty
                          ? const EmptyState(
                              icon: Icons.inbox_outlined,
                              title: 'No deals found',
                            )
                          : Column(
                              children: [
                                for (final data in userDeals)
                                  DealsWidget(data: data),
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

  // Full-bleed gradient hero: greeting/avatar + drawer/notification access.
  Widget _heroSection(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(22, topInset + 16, 22, 58),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFC45A06), Color(0xFF161616), Color(0xFF0A0A0A)],
          stops: [0.0, 0.52, 1.0],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -60,
            right: -40,
            child: Container(
              width: 220,
              height: 220,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color(0x4DF7821B), Colors.transparent],
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: onlineUser == null
                        ? SizedBox(
                            height: 44,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: LoadingAnimationWidget.fallingDot(
                                  color: Colors.white, size: 22),
                            ),
                          )
                        : Row(
                            children: [
                              _heroAvatar(),
                              const SizedBox(width: 11),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _greeting(),
                                    style: TextStyle(
                                        fontSize: 11.5,
                                        color: Colors.white.withOpacity(0.6),
                                        fontWeight: FontWeight.w500),
                                  ),
                                  const SizedBox(height: 1),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        onlineUser!.firstName,
                                        style: const TextStyle(
                                            fontFamily: 'Fraunces',
                                            fontSize: 17,
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600),
                                      ),
                                      VerifiedBadge(
                                          userId: onlineUser!.id, size: 17),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                  ),
                  Row(
                    children: [
                      _glassIconButton(Icons.notifications_none_rounded,
                          () => goTo(context, NotificationView(), false)),
                      const SizedBox(width: 8),
                      _glassIconButton(
                          Theme.of(context).brightness == Brightness.dark
                              ? Icons.light_mode_rounded
                              : Icons.dark_mode_rounded,
                          () => context
                              .read<ThemeModeProvider>()
                              .toggle(context)),
                      const SizedBox(width: 8),
                      _glassIconButton(Icons.menu_rounded,
                          () => _scaffoldKey.currentState!.openDrawer()),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroAvatar() {
    final hasImage = onlineUser!.profileImage != null &&
        onlineUser!.profileImage.toString().isNotEmpty;
    return Container(
      width: 44,
      height: 44,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.25), width: 2),
      ),
      child: ClipOval(
        child: hasImage
            ? Image.network(onlineUser!.profileImage, fit: BoxFit.cover)
            : Image.asset(imageRounte(name: avatarImage), fit: BoxFit.cover),
      ),
    );
  }

  Widget _glassIconButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.14),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.22)),
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Widget _quickActionsRow(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _actionCircle(
              Icons.file_upload_outlined,
              'Uploads',
              context.palette.accent,
              context.palette.accent.withOpacity(0.14),
              () => goTo(context, HouseUploadScreen(), false)),
          const SizedBox(width: 14),
          _actionCircle(
              Icons.verified_outlined,
              'Verification',
              VerifiedBadge.blue,
              VerifiedBadge.blue.withOpacity(0.12),
              () => goTo(context, const AgentVerificationScreen(), false)),
          const SizedBox(width: 14),
          _actionCircle(
              Icons.edit_outlined,
              'Edit profile',
              const Color(0xFF3E6FB0),
              const Color(0x1F3E6FB0),
              () => goTo(context, EditProfile(), false)),
          if (onlineUser!.userType == 'Admin') ...[
            const SizedBox(width: 14),
            _actionCircle(
                Icons.people_outline,
                'Users',
                AppColors.success,
                AppColors.success.withOpacity(0.12),
                () => userListModal(context)),
          ],
        ],
      ),
    );
  }

  Widget _actionCircle(IconData icon, String label, Color iconColor, Color bg,
      VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 76,
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
              child: Icon(icon, color: iconColor, size: 21),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 11.5,
                  color: context.palette.textDark,
                  fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeb(BuildContext context) {
    return Theme(
      data: AppTheme.theme,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: AppColors.surface,
        endDrawer: onlineUser == null
            ? null
            : AppDrawer(sKey: _scaffoldKey, onlineUser: onlineUser!),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: userProfile()),
                        _iconButton(
                          Icons.notifications_none_rounded,
                          () => goTo(context, NotificationView(), false),
                        ),
                        const SizedBox(width: 10),
                        _iconButton(
                          Icons.settings_outlined,
                          () => _scaffoldKey.currentState?.openEndDrawer(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const SizedBox(height: 28),
                    Text(
                      'Actions',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _actionTile(Icons.add, 'Uploads',
                            () => goTo(context, HouseUploadScreen(), false)),
                        if (onlineUser != null &&
                            onlineUser!.userType == 'Admin')
                          _actionTile(Icons.account_box, 'Users',
                              () => userListModal(context)),
                        _actionTile(Icons.edit_outlined, 'Edit profile',
                            () => goTo(context, EditProfile(), false)),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Text(
                      'Inspections',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark),
                    ),
                    const SizedBox(height: 12),
                    (onlineUser == null || isLoading)
                        ? Padding(
                            padding: const EdgeInsets.all(24),
                            child: Center(
                                child: CircularProgressIndicator(
                                    color: AppColors.primary)),
                          )
                        : userDeals.isEmpty
                            ? const EmptyState(
                                icon: Icons.inbox_outlined,
                                title: 'No deals found',
                              )
                            : Column(
                                children: [
                                  for (final data in userDeals)
                                    DealsWidget(data: data),
                                ],
                              ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _iconButton(IconData icon, VoidCallback onTap) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: context.palette.background,
            borderRadius: BorderRadius.circular(12),
            boxShadow: AppShadows.card,
          ),
          child: Icon(icon, color: context.palette.textDark, size: 20),
        ),
      ),
    );
  }

  Widget _actionTile(IconData icon, String label, VoidCallback onTap) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: context.palette.accent),
              const SizedBox(width: 8),
              Text(label,
                  style: TextStyle(
                      color: context.palette.textDark, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  Widget userProfile() {
    return onlineUser == null
        ? LoadingAnimationWidget.fallingDot(color: white, size: 25)
        : Row(
            children: [
              Container(
                height: 50,
                width: 50,
                padding: EdgeInsets.all(3.0),
                decoration: BoxDecoration(
                    color: context.palette.paper,
                    border: Border.all(
                      width: 1.0,
                      color: context.palette.border,
                    ),
                    borderRadius: appRadius(50.0)),
                child: (onlineUser!.profileImage == null ||
                        onlineUser!.profileImage.toString().isEmpty)
                    ? ClipOval(
                        child: Image.asset(
                          imageRounte(name: avatarImage),
                          fit: BoxFit.cover,
                        ),
                      )
                    : ClipOval(
                        child: Image.network(
                        onlineUser!.profileImage,
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                      )),
              ),
              Padding(
                padding: EdgeInsets.all(8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Hi, ${onlineUser!.firstName}",
                      style: TextStyle(fontSize: 18, color: context.palette.accent),
                    ),
                    // GestureDetector(
                    //   onTap: () =>
                    //       goTo(context, const AgentVerificationScreen(), false),
                    //   child: Container(
                    //       decoration: BoxDecoration(
                    //         color: primaryColor.withOpacity(.1),
                    //         borderRadius: appRadius(10.0),
                    //       ),
                    //       padding: EdgeInsets.all(2.0),
                    //       child: Row(
                    //         children: [
                    //           w5(),
                    //           Text(
                    //             'verify account',
                    //             style: tStyle(color: primaryColor, size: 12.0),
                    //           ),
                    //           w5(),
                    //           Icon(
                    //             Icons.arrow_forward_ios,
                    //             size: 12,
                    //             color: primaryColor,
                    //           )
                    //         ],
                    //       )),
                    // )
                  ],
                ),
              )
            ],
          );
  }
}
