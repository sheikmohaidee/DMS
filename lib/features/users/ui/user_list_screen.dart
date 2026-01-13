// lib/features/routes/ui/route_crud_screen.dart
import 'package:beez_dms/app/app_context_provider.dart';
import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/users/models/user_model.dart';
import 'package:beez_dms/features/users/provder/user_provider.dart';
import 'package:beez_dms/shared/widgets/appbar_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class UserListScreen extends ConsumerWidget {
  const UserListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const title = 'Users';
    return Scaffold(
      appBar: AppBarWidget(title: title),
      body: const UserListScreenBody(),
    );
  }
}

class UserListScreenBody extends ConsumerWidget {
  const UserListScreenBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersStream = ref.watch(userRepositoryProvider).getAllUsers();

    return StreamBuilder<List<UserModel>>(
      stream: usersStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text('Error: ${snapshot.error}'),
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final users = snapshot.data!;

        return Scaffold(
          body: ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              if (user.phoneNo == TEST_NUMBER) {
                return Container();
              }
              return ListTile(
                leading: const Icon(Icons.person),
                title: Text(user.name,
                    style: const TextStyle(fontWeight: FontWeight.w500)),
                subtitle: Text(user.role.toUpperCase()),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (user.role == AppContext.salesman.name &&
                        user.deviceId.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.logout_rounded),
                        onPressed: () {
                          _forceLogoutUser(ref, user, context);
                        },
                      ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

Future<void> _forceLogoutUser(
    WidgetRef ref, UserModel user, BuildContext context) async {
  final scaffoldMessenger = ScaffoldMessenger.of(context);
  try {
    await ref.read(userRepositoryProvider).forceLogoutUser(user);
    Navigator.pop(context);
    scaffoldMessenger.showSnackBar(
      const SnackBar(content: Text('Force logout successfully')),
    );
  } catch (e) {
    scaffoldMessenger.showSnackBar(
      SnackBar(content: Text('Failed to force logout: $e')),
    );
  }
}
