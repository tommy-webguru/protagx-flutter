import 'package:flutter_bloc/flutter_bloc.dart';

class PageViewCubit extends Cubit<int> {
  PageViewCubit() : super(0);

  Future<void> jumpToPage(int page) async {
    emit(page);
  }
}