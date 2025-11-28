import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import 'application.dart';
import 'draft.dart';
import 'order.dart';
import 'overlay_screen.dart';
import 'page_view_cubit.dart';
import 'process_consumer_page.dart';
import 'store.dart';

class ProcessResumePage extends StatelessWidget {
  const ProcessResumePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<Store, Draft>(
        builder: (context, store, draft, child) {
          Application application = draft.getDraft();
print("######## ProcessResumePage current page ${application.currentPage}");
print("######## ProcessResumePage draft anchor ${draft.getAnchor()}");
          return MultiBlocProvider(
              providers: [
                ChangeNotifierProvider<Order>(create: (_) => Order()..initOrder(application, store.eventCategories)),
                BlocProvider<PageViewCubit>(create: (context) => PageViewCubit()..jumpToPage(application.currentPage)),
              ],
              child: ProcessConsumerPage(overlayScreen: application.currentPage == 4 ? OverlayScreen.summary : OverlayScreen.booking)
          );
        }
    );
  }
}