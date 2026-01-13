// lib/features/routes/ui/route_crud_screen.dart
import 'package:beez_dms/app/app_context_provider.dart';
import 'package:beez_dms/features/routes/models/route_model.dart';
import 'package:beez_dms/features/routes/provider/route_repository.dart';
import 'package:beez_dms/features/routes/ui/add_edit_route_screen.dart';
import 'package:beez_dms/shared/widgets/appbar_widget.dart';
import 'package:beez_dms/shared/widgets/delete_confirm_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RouteListScreen extends ConsumerWidget {
  const RouteListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appContext = ref.watch(appContextProvider);
    if (appContext != AppContext.customer.name) {
      return const Scaffold(
        body: Center(
          child: Text('Access denied. Only admins can manage routes.'),
        ),
      );
    }

    const title = 'Routes';
    return Scaffold(
      appBar: AppBarWidget(
        title: title,
       isVisibleAddButton: true,
        onAddPressed: () => _onAddRoutePressed(context),
        ),
      body: const RouteListScreenBody(),
    );
  }
}

class RouteListScreenBody extends ConsumerWidget {
  const RouteListScreenBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routesStream =
        ref.watch(routeRepositoryProvider.notifier).getAllRoutes();

    return StreamBuilder<List<RouteModel>>(
      stream: routesStream,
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

        final routes = snapshot.data!;

        return Scaffold(
        
          body: ListView.builder(
            itemCount: routes.length,
            itemBuilder: (context, index) {
              final route = routes[index];

              return ListTile(
                title: Text(route.name),
                subtitle: Text(route.vehicleId),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () {
                        _onEditRoutePressed(context, route);
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => deleteCofirmDialog(
                          context,
                          route.name,
                          route.vehicleId,
                          () => _deleteRoute(ref, route.routeId, context)),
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

void _onEditRoutePressed(BuildContext context, RouteModel route) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => AddEditRouteScreen(route: route),
    ),
  );
}

void _onAddRoutePressed(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const AddEditRouteScreen(),
    ),
  );
}

Future<void> _deleteRoute(
    WidgetRef ref, String routeId, BuildContext context) async {
  final scaffoldMessenger = ScaffoldMessenger.of(context);
  try {
    await ref.read(routeRepositoryProvider.notifier).deleteRoute(routeId);
    Navigator.pop(context);
    scaffoldMessenger.showSnackBar(
      const SnackBar(content: Text('Route deleted successfully')),
    );
  } catch (e) {
    scaffoldMessenger.showSnackBar(
      SnackBar(content: Text('Failed to delete route: $e')),
    );
  }
}
