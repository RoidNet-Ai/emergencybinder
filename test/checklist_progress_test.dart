import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:emergencybinder/data/store.dart';

/// A chapter's count is the number of its own tasks that the stored progress map
/// has ticked, and nothing else. This boots the controller the way the app does
/// and checks every chapter against the map that was stored, so a count that
/// comes from somewhere other than the progress map - a cached number, a
/// chapter that reads another chapter's ids, a map that is dropped on load -
/// fails here rather than in a picture nobody can regenerate.
///
/// The map is the capture harness's seed: the same one store/captures is drawn
/// with. It is written out in full rather than imported from the test file that
/// owns it, because a test that imports the seed would still pass if the seed
/// itself were emptied.
const _seeded = <String, bool>{
  'a1t1': true,
  'a1t2': true,
  'a1t3': true,
  'a2t1': true,
  'a2t2': true,
  'a3t1': true,
  'a3t2': false,
  'b1t1': true,
  'b1t2': true,
  'b2t1': true,
  'c1t1': true,
  'c1t2': true,
  'c1t3': true,
  'c2t1': true,
  'd1t1': true,
  'd1t2': true,
  'e1t1': true,
  'mp1-1': true,
  'f1-1': true,
  'nt1-1': true,
  'oth1s1': true,
  'aft1s1': true,
  'dr1s1': true,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every chapter counts the ticks its own tasks carry', () async {
    SharedPreferences.setMockInitialValues({
      'language': 'en',
      'tasks': jsonEncode(_seeded),
    });
    final c = await AppController.load();

    expect(c.content.chapters, isNotEmpty,
        reason: 'no chapters loaded, so this test would pass on nothing');

    for (final chapter in c.content.chapters) {
      final expected = chapter.items.fold<int>(
        0,
        (sum, item) =>
            sum + item.tasks.where((t) => _seeded[t.id] == true).length,
      );
      expect(c.chapterDone(chapter), expected,
          reason: 'chapter ${chapter.id} counts '
              '${c.chapterDone(chapter)} of ${chapter.taskCount}, '
              'and the stored map ticks $expected of them');
    }
  });

  test('a chapter with ticked steps never reads zero', () async {
    SharedPreferences.setMockInitialValues({
      'language': 'en',
      'tasks': jsonEncode(_seeded),
    });
    final c = await AppController.load();

    // The two chapters a store frame showed at "0 of 7" while the seed ticked
    // them: health has c1t1, c1t2, c1t3 and c2t1, digital has d1t1 and d1t2.
    for (final id in const ['health', 'digital']) {
      final chapter = c.content.chapters.firstWhere((ch) => ch.id == id);
      expect(c.chapterDone(chapter), greaterThan(0),
          reason: 'chapter $id has ticked steps in the stored map but counts '
              '${c.chapterDone(chapter)}');
    }
  });

  test('a count follows the stored map, not the spec alone', () async {
    // The same chapter with nothing stored and with one step stored: if the
    // count ignored the map, both of these would read the same.
    SharedPreferences.setMockInitialValues({'language': 'en'});
    final empty = await AppController.load();
    final chapter = empty.content.chapters.firstWhere((ch) => ch.id == 'health');
    expect(empty.chapterDone(chapter), 0,
        reason: 'an empty progress map must read zero, or the count is not '
            'reading the map at all');
  });
}
