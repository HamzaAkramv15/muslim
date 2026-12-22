import 'package:drift/drift.dart' show OrderingTerm, OrderingMode;
import 'package:material_ui/material_ui.dart';

import '../app_services.dart';
import '../core/design/components.dart';
import '../core/design/theme.dart';
import '../data/app_database.dart';
import '../features/notes/notes_repo.dart';
import '../features/quran/surah_info.dart';
import '../l10n/app_localizations.dart';
import 'labels.dart';
import 'hadith_screens.dart';
import 'reader_screen.dart';
import 'search_screen.dart';

/// Personal space: where you stopped and what you saved. All of it stays on
/// this device.
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key, required this.services});
  final AppServices services;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final t = Theme.of(context).textTheme;
    final db = services.db;
    final last = services.settings.value.lastRead;
    return StreamBuilder<List<Bookmark>>(
      stream:
          (db.select(db.bookmarks)..orderBy([
                (b) => OrderingTerm(
                  expression: b.createdAt,
                  mode: OrderingMode.desc,
                ),
              ]))
              .watch(),
      builder: (context, snap) {
        final marks = snap.data ?? const <Bookmark>[];
        return ListView(
          padding: const EdgeInsets.only(bottom: Space.huge),
          children: [
            PageHeader(
              title: l.libraryTitle,
              image: 'assets/images/scenes/library_interior.webp',
              actions: [
                IconButton(
                  tooltip: l.searchTitle,
                  icon: const Icon(Icons.search),
                  onPressed: () => openSearch(context, services),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.l),
              child: Reveal(
                child: GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: Space.m,
                  crossAxisSpacing: Space.m,
                  childAspectRatio: 1.45,
                  children: [
                    _tile(
                      c,
                      t,
                      Icons.bookmark_border,
                      l.libraryBookmarks,
                      '${marks.length}',
                      true,
                    ),
                    _tile(
                      c,
                      t,
                      Icons.menu_book_outlined,
                      l.libraryLastRead,
                      last == null
                          ? '–'
                          : surahLabel(context, services.surahs[last.$1 - 1]),
                      last != null,
                      onTap: last == null
                          ? null
                          : () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ReaderScreen(
                                  services: services,
                                  surah: last.$1,
                                  initialAyah: last.$2,
                                ),
                              ),
                            ),
                    ),
                    _tile(
                      c,
                      t,
                      Icons.format_quote,
                      l.hadithTitle,
                      '',
                      true,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              HadithLibraryScreen(services: services),
                        ),
                      ),
                    ),
                    _tile(
                      c,
                      t,
                      Icons.back_hand_outlined,
                      l.learnDuas,
                      l.learnPending,
                      false,
                    ),
                  ],
                ),
              ),
            ),
            SectionTitle(l.libraryBookmarks),
            if (marks.isEmpty)
              EmptyState(title: l.libraryEmptyTitle, body: l.libraryEmptyBody)
            else
              for (var i = 0; i < marks.length; i++)
                _bookmarkRow(context, marks[i], c, t, i == marks.length - 1),
            SectionTitle(l.libraryNotes),
            StreamBuilder<List<Note>>(
              stream: NotesRepo(db).watchAll(),
              builder: (context, ns) {
                final notes = ns.data ?? const <Note>[];
                if (notes.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Space.page),
                    child: Text(l.libraryNotesEmpty, style: t.bodyMedium),
                  );
                }
                return Column(
                  children: [for (final n in notes) _noteRow(context, n, l, t)],
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _tile(
    AppColors c,
    TextTheme t,
    IconData icon,
    String title,
    String sub,
    bool active, {
    VoidCallback? onTap,
  }) {
    return Opacity(
      opacity: active ? 1 : 0.65,
      child: CreamCard(
        onTap: onTap,
        padding: const EdgeInsets.all(Space.m),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: c.primary, size: 28),
            const SizedBox(height: Space.xs),
            Text(
              title,
              style: t.titleSmall,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              sub,
              style: t.labelMedium,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _noteRow(
    BuildContext context,
    Note n,
    AppLocalizations l,
    TextTheme t,
  ) {
    final parts = n.itemId.split(':'); // quran:S:A
    final s = int.parse(parts[1]), a = int.parse(parts[2]);
    final surah = services.surahs[s - 1];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: 4),
      child: CreamCard(
        radius: 16,
        padding: const EdgeInsets.fromLTRB(
          Space.l,
          Space.s,
          Space.xs,
          Space.s,
        ),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                ReaderScreen(services: services, surah: s, initialAyah: a),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(verseRef(context, surah, a), style: t.labelMedium),
                  const SizedBox(height: 2),
                  Text(n.body, style: t.bodyMedium),
                ],
              ),
            ),
            IconButton(
              tooltip: l.noteDelete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => NotesRepo(services.db).remove(n.id),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bookmarkRow(
    BuildContext context,
    Bookmark b,
    AppColors c,
    TextTheme t,
    bool last,
  ) {
    final parts = b.itemId.split(':'); // quran:S:A
    final s = int.parse(parts[1]), a = int.parse(parts[2]);
    final surah = services.surahs[s - 1];
    final ayah = services.quran.firstWhere((x) => x.surah == s && x.ayah == a);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: 4),
      child: CreamCard(
        radius: 16,
        padding: const EdgeInsets.symmetric(
          horizontal: Space.l,
          vertical: Space.m,
        ),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                ReaderScreen(services: services, surah: s, initialAyah: a),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              splitBasmala(ayah, services.basmala).rest,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: AppType.quran,
                fontSize: 24,
                height: 1.9,
                color: c.ink,
              ),
            ),
            const SizedBox(height: Space.xs),
            Text(verseRef(context, surah, a), style: t.labelMedium),
          ],
        ),
      ),
    );
  }
}
