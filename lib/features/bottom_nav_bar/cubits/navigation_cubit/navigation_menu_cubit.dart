import 'package:flutter_bloc/flutter_bloc.dart';

part 'navigation_menu_state.dart';

class NavigationMenuCubit extends Cubit<NavigationMenuState> {
  NavigationMenuCubit() : super(NavigationMenuInitial());

  int currentPageIndex = 0;

  void goToPage(int index) {
    currentPageIndex = index;
    emit(PageLoaded(index: index));
  }

  void updateIndicatorIndex(int index) {
    currentPageIndex = index;
    emit(IndexUpdated(index: index));
  }
}
