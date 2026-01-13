// ignore_for_file: use_build_context_synchronously

import 'package:beez_dms/app/app_context_provider.dart';
import 'package:beez_dms/features/users/provder/user_provider.dart';
import 'package:beez_dms/shared/widgets/appbar_background.dart';
import 'package:beez_dms/shared/widgets/logout_dalog.dart';
import 'package:beez_dms/shared/widgets/profile_menu_card.dart';
import 'package:beez_dms/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    const title = 'Profile';
    final user = ref.watch(userProvider);

    if (user == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Scaffold(
      body: SingleChildScrollView(
        child: Stack(
          children: [
            AppBarBackGround(context, 220),
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 60),
                  child: Text(title,
                      style: TextStyle(
                          color: AppTheme.appBarTextColor,
                          fontWeight: FontWeight.w500,
                          fontSize: 20)),
                ),
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(top: 70),
                    height: 110,
                    width: 110,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: AssetImage("images/user-avatar.png"),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  user.name,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF2A232D)),
                ),
                const SizedBox(height: 4),
                Text(
                  user.role.toUpperCase(),
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF616161)),
                ),
                const SizedBox(height: 30),
                if (user.role == AppContext.admin.name) ...[
                  ProfileMenuCard(
                    context,
                    title: "Product Management",
                    subtitle: "Manage your product by creating/editing",
                    leadingIcon: Icons.inventory_2_outlined,
                    routeName: '/productList',
                  ),
                  const SizedBox(height: 20),
                ],
                ProfileMenuCard(
                  context,
                  title: "Customer Management",
                  subtitle: "Manage customers by creating/editing",
                  leadingIcon: Icons.people_alt_outlined,
                  routeName: '/customerList',
                ),
                const SizedBox(height: 20),
                if (user.role == AppContext.admin.name) ...[
                  ProfileMenuCard(
                    context,
                    title: "Route Management",
                    subtitle: "Manage your routes by creating/editing",
                    leadingIcon: Icons.route_outlined,
                    routeName: '/routeList',
                  ),
                  const SizedBox(height: 20),
                ],
                if (user.role == AppContext.admin.name) ...[
                  ProfileMenuCard(
                    context,
                    title: "User Management",
                    subtitle: "Manage your users force logout",
                    leadingIcon: Icons.supervised_user_circle_outlined,
                    routeName: '/userList',
                  ),
                  const SizedBox(height: 20),
                ],
                ProfileMenuCard(
                  context,
                  title: "Printer Management",
                  subtitle: "Manage and configure your printers",
                  leadingIcon: Icons.print_outlined,
                  routeName: '/printerSetup',
                ),
                const SizedBox(height: 20),
                ProfileMenuCard(
                  context,
                  title: "Logout",
                  subtitle: "Secure your account by logging out",
                  leadingIcon: Icons.logout_outlined,
                  onTap: () {
                    logOutshowDialog(context, user.userId, ref);
                  },
                ),
                const SizedBox(height: 20),
                FutureBuilder<PackageInfo>(
                  future: PackageInfo.fromPlatform(),
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      final info = snapshot.data!;
                      return Text(
                        'Version: ${info.version} (${info.buildNumber})',
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade500),
                      );
                    } else {
                      return const Text("No version info");
                    }
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
