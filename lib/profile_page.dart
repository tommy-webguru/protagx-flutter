import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import 'loading_provider.dart';
import 'page_view_cubit.dart';
import 'profile_consumer_page.dart';
import 'scroll_container.dart';

class ProfilePage extends StatelessWidget {
  final bool isMobile;

  const ProfilePage({super.key, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
        providers: [
          ChangeNotifierProvider<LoadingProvider>(create: (context) => LoadingProvider()),
          BlocProvider<PageViewCubit>(create: (context) => PageViewCubit()),
        ],
        child: ScrollContainer(bottomSpacer: 0.0,
        child: Padding(padding: EdgeInsets.only(top:20.0, bottom: 40.0), child: ProfileConsumerPage(isMobile: isMobile))));
  }
}