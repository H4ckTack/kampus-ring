// Sahip: Ertuğrul Sarı (@Rainbow23ss) — Branch: feat/ertugrul-duraklar-favoriler
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../data/mock_data.dart';
import '../models/bus_stop.dart';
import '../models/favorite_note.dart';
import '../providers/transit_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/stop_list_card.dart';
import '../widgets/transit_status_banner.dart';
import 'stop_detail_screen.dart';

/// 4. Favorilerim & Zamanlama Notları Ekranı.
class FavoritesScreen extends StatelessWidget {
  final AppState appState;

  const FavoritesScreen({super.key, required this.appState});

  /// Canlı durak listesi; API'ye ulaşılamadıysa favori ve notlar görünür kalsın
  /// diye yerleşik durak listesi (araç bilgisi olmadan) kullanılır.
  static List<BusStop> _stopsFrom(TransitProvider transit) =>
      transit.hasData ? transit.stops : MockData.stops;

  void _openStop(BuildContext context, BusStop stop) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ListenableBuilder(
          listenable: appState,
          builder: (_, _) => StopDetailScreen(stop: stop, appState: appState),
        ),
      ),
    );
  }

  Future<void> _openNoteForm(BuildContext context, {FavoriteNote? note}) async {
    final result = await showModalBottomSheet<_NoteFormResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => NoteFormSheet(
        stops: _stopsFrom(context.read<TransitProvider>()),
        initialNote: note,
        favoriteStopIds: appState.favoriteStopIds,
        defaultStopId: appState.defaultStopId,
      ),
    );
    if (result == null) return;

    if (note == null) {
      appState.addNote(
        stopId: result.stopId,
        targetTime: result.targetTime,
        note: result.note,
      );
    } else {
      appState.updateNote(
        id: note.id,
        stopId: result.stopId,
        targetTime: result.targetTime,
        note: result.note,
      );
    }

    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(note == null ? 'Not eklendi.' : 'Not güncellendi.'),
        ),
      );
  }

  Future<void> _confirmDelete(BuildContext context, FavoriteNote note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.delete_outline),
        title: const Text('Not silinsin mi?'),
        content: Text('"${note.note}" notu kalıcı olarak silinecek.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.occupancyHigh,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      _deleteWithUndo(context, note);
    }
  }

  void _deleteWithUndo(BuildContext context, FavoriteNote note) {
    appState.deleteNote(note.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: const Text('Not silindi.'),
          action: SnackBarAction(
            label: 'Geri Al',
            onPressed: () => appState.addNote(
              stopId: note.stopId,
              targetTime: note.targetTime,
              note: note.note,
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final transit = context.watch<TransitProvider>();

    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final favStops =
            _stopsFrom(transit)
                .where((stop) => appState.isFavorite(stop.id))
                .toList()
              ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
        final notes = List<FavoriteNote>.from(appState.notes)
          ..sort((a, b) => a.targetTime.compareTo(b.targetTime));
        final isEmpty = favStops.isEmpty && notes.isEmpty;

        return Scaffold(
          appBar: AppBar(title: const Text('Favorilerim & Notlar')),
          floatingActionButton: FloatingActionButton.extended(
            key: const Key('add_note_fab'),
            onPressed: () => _openNoteForm(context),
            icon: const Icon(Icons.add),
            label: const Text('Not Ekle'),
          ),
          body: isEmpty
              ? EmptyStateWidget(
                  icon: Icons.favorite_border,
                  title: 'Henüz favori durak veya not yok',
                  message:
                      'Durak detayından kalp simgesiyle favori ekleyebilir ya da '
                      'aşağıdaki butonla ilk zamanlama notunu oluşturabilirsiniz.',
                  accentColor: AppColors.exitMaroon,
                )
              : RefreshIndicator(
                  onRefresh: () => transit.loadAll(isRefresh: true),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(top: 8, bottom: 96),
                    children: [
                      TransitStatusBanner(transit: transit),
                      _SectionHeader(
                        icon: Icons.favorite,
                        title: 'Favori Duraklar',
                        count: favStops.length,
                      ),
                      if (favStops.isEmpty)
                        const _InlineHint(
                          text:
                              'Favori durak yok. Duraklar sekmesinden kalp '
                              'simgesine dokunarak ekleyebilirsiniz.',
                        )
                      else
                        ...favStops.map(
                          (stop) => StopListCard(
                            key: ValueKey('fav_${stop.id}'),
                            stop: stop,
                            nearestVehicle: transit
                                .busesSortedForStop(stop.id)
                                .firstOrNull,
                            isFavorite: true,
                            isDefault: appState.defaultStopId == stop.id,
                            onFavoriteToggle: () =>
                                appState.toggleFavorite(stop.id),
                            onTap: () => _openStop(context, stop),
                          ),
                        ),
                      const SizedBox(height: 12),
                      _SectionHeader(
                        icon: Icons.schedule,
                        title: 'Zamanlama Notları',
                        count: notes.length,
                      ),
                      if (notes.isEmpty)
                        const _InlineHint(
                          text:
                              'Henüz not yok. "Not Ekle" ile biniş saatinizi '
                              've hatırlatmanızı kaydedin.',
                        )
                      else
                        ...notes.map(
                          (note) => _NoteCard(
                            key: ValueKey('note_${note.id}'),
                            note: note,
                            stop: transit.stopById(note.stopId),
                            onEdit: () => _openNoteForm(context, note: note),
                            onDelete: () => _confirmDelete(context, note),
                            onDismissed: () => _deleteWithUndo(context, note),
                            onOpenStop: () => _openStop(
                              context,
                              transit.stopById(note.stopId),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final int count;

  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final color = isDark ? theme.colorScheme.primary : AppColors.navy;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineHint extends StatelessWidget {
  final String text;

  const _InlineHint({required this.text});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Text(
        text,
        style: TextStyle(
          color: isDark ? Colors.white70 : AppColors.mutedText,
          fontSize: 13,
        ),
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  final FavoriteNote note;
  final BusStop stop;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onDismissed;
  final VoidCallback onOpenStop;

  const _NoteCard({
    super.key,
    required this.note,
    required this.stop,
    required this.onEdit,
    required this.onDelete,
    required this.onDismissed,
    required this.onOpenStop,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? Colors.white70 : AppColors.mutedText;
    final accent = StopListCard.accentFor(stop);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Dismissible(
        key: ValueKey('dismiss_${note.id}'),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => onDismissed(),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24),
          decoration: BoxDecoration(
            color: AppColors.occupancyHigh,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.delete_outline, color: Colors.white),
        ),
        child: Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onEdit,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 62,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.teal.withValues(
                        alpha: isDark ? 0.3 : 0.1,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.alarm,
                          size: 16,
                          color: isDark ? Colors.white : AppColors.teal,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          note.targetTime,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: isDark ? Colors.white : AppColors.teal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InkWell(
                          onTap: onOpenStop,
                          borderRadius: BorderRadius.circular(6),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: accent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  '${stop.code} • ${stop.name}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          note.note,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          stop.direction.label,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Not seçenekleri',
                    icon: Icon(Icons.more_vert, color: muted),
                    onSelected: (value) {
                      if (value == 'edit') onEdit();
                      if (value == 'delete') onDelete();
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: ListTile(
                          leading: Icon(Icons.edit_outlined),
                          title: Text('Düzenle'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: ListTile(
                          leading: Icon(Icons.delete_outline),
                          title: Text('Sil'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NoteFormResult {
  final String stopId;
  final String targetTime;
  final String note;

  const _NoteFormResult({
    required this.stopId,
    required this.targetTime,
    required this.note,
  });
}

/// Not ekleme / düzenleme formu (form doğrulamalı alt sayfa).
class NoteFormSheet extends StatefulWidget {
  final List<BusStop> stops;
  final FavoriteNote? initialNote;
  final Set<String> favoriteStopIds;
  final String defaultStopId;

  const NoteFormSheet({
    super.key,
    required this.stops,
    this.initialNote,
    required this.favoriteStopIds,
    required this.defaultStopId,
  });

  @override
  State<NoteFormSheet> createState() => _NoteFormSheetState();
}

class _NoteFormSheetState extends State<NoteFormSheet> {
  static final RegExp _timePattern = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');
  static const int _maxNoteLength = 160;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _timeController;
  late final TextEditingController _noteController;
  late String _stopId;

  bool get _isEditing => widget.initialNote != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialNote;
    _timeController = TextEditingController(text: initial?.targetTime ?? '');
    _noteController = TextEditingController(text: initial?.note ?? '');
    _stopId =
        initial?.stopId ??
        (widget.favoriteStopIds.isNotEmpty
            ? widget.favoriteStopIds.first
            : widget.defaultStopId);
    // Dropdown, listede olmayan bir değeri kabul etmez.
    if (!widget.stops.any((stop) => stop.id == _stopId)) {
      _stopId = widget.stops.first.id;
    }
  }

  @override
  void dispose() {
    _timeController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  List<BusStop> get _orderedStops {
    final favs = <BusStop>[];
    final others = <BusStop>[];
    for (final stop in widget.stops) {
      (widget.favoriteStopIds.contains(stop.id) ? favs : others).add(stop);
    }
    return [...favs, ...others];
  }

  Future<void> _pickTime() async {
    TimeOfDay initial = TimeOfDay.now();
    final text = _timeController.text.trim();
    if (_timePattern.hasMatch(text)) {
      final parts = text.split(':');
      initial = TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
    }
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      helpText: 'Hedef biniş saati',
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked == null) return;
    final hh = picked.hour.toString().padLeft(2, '0');
    final mm = picked.minute.toString().padLeft(2, '0');
    setState(() => _timeController.text = '$hh:$mm');
    _formKey.currentState?.validate();
  }

  String? _validateTime(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Lütfen hedef saati girin.';
    if (!_timePattern.hasMatch(v)) {
      return 'Saat SS:DD biçiminde olmalı (ör. 08:10).';
    }
    return null;
  }

  String? _validateNote(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Not alanı boş bırakılamaz.';
    if (v.length < 3) return 'Not en az 3 karakter olmalı.';
    if (v.length > _maxNoteLength) {
      return 'Not en fazla $_maxNoteLength karakter olabilir.';
    }
    return null;
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      _NoteFormResult(
        stopId: _stopId,
        targetTime: _timeController.text.trim(),
        note: _noteController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isEditing ? 'Notu Düzenle' : 'Yeni Zamanlama Notu',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Durak, hedef biniş saati ve kısa bir hatırlatma ekleyin.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.brightness == Brightness.dark
                      ? Colors.white70
                      : AppColors.mutedText,
                ),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                key: const Key('note_stop_field'),
                initialValue: _stopId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Durak',
                  prefixIcon: Icon(Icons.place_outlined),
                ),
                items: _orderedStops
                    .map(
                      (stop) => DropdownMenuItem(
                        value: stop.id,
                        child: Row(
                          children: [
                            if (widget.favoriteStopIds.contains(stop.id))
                              const Padding(
                                padding: EdgeInsets.only(right: 6),
                                child: Icon(
                                  Icons.favorite,
                                  size: 14,
                                  color: AppColors.exitMaroon,
                                ),
                              ),
                            Expanded(
                              child: Text(
                                '${stop.code} • ${stop.name}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
                validator: (value) =>
                    value == null ? 'Lütfen bir durak seçin.' : null,
                onChanged: (value) {
                  if (value != null) setState(() => _stopId = value);
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('note_time_field'),
                controller: _timeController,
                keyboardType: TextInputType.datetime,
                textInputAction: TextInputAction.next,
                maxLength: 5,
                decoration: InputDecoration(
                  labelText: 'Hedef saat',
                  hintText: '08:10',
                  counterText: '',
                  prefixIcon: const Icon(Icons.schedule),
                  suffixIcon: IconButton(
                    tooltip: 'Saat seç',
                    icon: const Icon(Icons.access_time_filled),
                    onPressed: _pickTime,
                  ),
                ),
                validator: _validateTime,
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('note_text_field'),
                controller: _noteController,
                maxLines: 3,
                minLines: 2,
                maxLength: _maxNoteLength,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Not',
                  hintText: 'ör. 102 kalabalıksa sonraki aracı bekle.',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.edit_note),
                ),
                validator: _validateNote,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Vazgeç'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      key: const Key('note_save_button'),
                      onPressed: _submit,
                      icon: Icon(_isEditing ? Icons.check : Icons.add),
                      label: Text(_isEditing ? 'Güncelle' : 'Kaydet'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
