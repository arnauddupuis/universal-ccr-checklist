// The cases of the "About" tab of a list (task D of wave 1, decision D86
// (c); test/ui/screen_cases/screen_case.dart says what a case is): the tab
// of the SHIPPED Sidewinder list as the decoder reads it; INVENTED tabs
// (test/ui/about/about_fixtures.dart): two documents, one with a revision
// and one with none printed, and a document whose name and revision are
// not decided, under the draft notice; a list that names no document, its
// title and kind not decided; a list no longer shipped; a tab that cannot
// be read.
import 'package:universal_ccr_checklist/ui/about/about_screen.dart';

import '../../support/app_fixtures.dart';
import '../../support/units_fixtures.dart' show FailingCatalogue;
import '../about/about_fixtures.dart';
import 'screen_case.dart';

/// The tab, in the states worth trying.
final List<ScreenCase> aboutCases = [
  ScreenCase(
    name: 'the About tab of the shipped Sidewinder list',
    screen: AboutScreen,
    data: () => FixedApplicationData(
      catalogue: FixedCatalogue(
        inventedCatalogue(),
        abouts: {1: shippedAbout(listId: 'sidewinder.L1')},
      ),
    ),
    open: (tester) => openAboutOf(tester, 1),
  ),
  ScreenCase(
    name:
        'the About tab of a draft list: a document with its revision, one '
        'that prints none, one whose name and revision are not decided',
    screen: AboutScreen,
    data: () => FixedApplicationData(catalogue: inventedAboutCatalogue()),
    open: (tester) => openAboutOf(tester, 1),
  ),
  ScreenCase(
    name:
        'the About tab of a list that names no document, its title and its '
        'kind not decided',
    screen: AboutScreen,
    data: () => FixedApplicationData(catalogue: inventedAboutCatalogue()),
    open: (tester) => openAboutOf(tester, 3),
  ),
  ScreenCase(
    name: 'the About tab of a list no longer shipped',
    screen: AboutScreen,
    data: () => FixedApplicationData(catalogue: inventedAboutCatalogue()),
    open: (tester) => openAboutOf(tester, 99),
  ),
  ScreenCase(
    name: 'the About tab of a list that cannot be read',
    screen: AboutScreen,
    data: () => FixedApplicationData(catalogue: FailingCatalogue()),
    open: (tester) => openAboutOf(tester, 1),
  ),
];
