import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'edit_image_page.dart';
import 'page_view_cubit.dart';
import 'profile_edit.dart';

//https://gist.github.com/collinjackson/4fddbfa2830ea3ac033e34622f278824
class ProfileConsumerPage extends StatelessWidget {
  final bool isMobile;

  const ProfileConsumerPage({super.key, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      ProfileEdit(isMobile: isMobile),
      EditImagePage(isMobile: isMobile),
    ];

    return BlocConsumer<PageViewCubit, int>(
        builder: (context, page) {
          return pages[page];
        },
        listener: (context, page) {
          //controller.jumpToPage(page);
        }
    );
  }
}
