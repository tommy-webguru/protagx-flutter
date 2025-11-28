import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:vhp/event_type.dart';

import 'overlay_screen.dart';
import 'application.dart';
import 'draft.dart';
import 'order.dart';
import 'page_view_cubit.dart';
import 'process_consumer_page.dart';
import 'store.dart';
import 'time_slot.dart';

class ProcessPage extends StatefulWidget {
  final String fragment;
  const ProcessPage({super.key, this.fragment = ''});

  @override
  State<ProcessPage> createState() => ProcessPageState();
}

class ProcessPageState extends State<ProcessPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      Store store = context.read<Store>();
      Draft draft = context.read<Draft>();
      Application application = draft.getDraft();

      TimeSlot timeSlot = application.timeSlot;
      if (timeSlot.startTime.year == 0) {
        timeSlot.startTime = Store.getLeadTime(store.timeSlot.startTime, 1);
        timeSlot.endTime = Store.getLeadTime(store.timeSlot.endTime, 1);
        application.setTimeSlot(timeSlot);
      }

      switch (widget.fragment) {
        case "markets":
          application.eventType = EventType.market;
          draft.eventType = EventType.market;
          break;
        case "culture":
          application.eventType = EventType.culture;
          draft.eventType = EventType.culture;
          break;
        case "info":
          application.eventType = EventType.info;
          draft.eventType = EventType.info;
          break;
      }

      application.location = store.location;
      application.nonprofit = store.nonprofit;

      draft.updateEventType(application.eventType);
    });
  }

  @override
  void didUpdateWidget(covariant ProcessPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.fragment != oldWidget.fragment) {
      setState(() {

      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<Store, Draft>(
        builder: (context, store, draft, child) {
          Application application = draft.getDraft();
          application.setLocation(store.location);
          draft.setDraft(application);

          return MultiBlocProvider(
              providers: [
                ChangeNotifierProvider<Order>(create: (_) => Order()..initOrder(application, store.eventCategories)),
                BlocProvider<PageViewCubit>(create: (context) => PageViewCubit()),
              ],
              child: ProcessConsumerPage(overlayScreen: draft.eventType == EventType.none ? OverlayScreen.help : OverlayScreen.calendar)
          );
        }
    );
  }
}