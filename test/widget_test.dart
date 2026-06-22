import 'package:flutter_test/flutter_test.dart';
import 'package:peblo_story_buddy/main.dart';

void main() {
  testWidgets('App launches successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const PebloStoryBuddyApp());

    expect(find.byType(PebloStoryBuddyApp), findsOneWidget);
  });
}
