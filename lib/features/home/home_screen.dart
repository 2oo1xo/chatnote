import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/formatters.dart';
import '../../data/models/folder.dart';
import '../../data/models/note.dart';
import '../../data/repositories/folder_repository.dart';
import '../../data/repositories/note_repository.dart';
import '../../data/services/attachment_service.dart';
import '../../data/services/backup_service.dart';
import '../../shared/dialogs.dart';
import '../../shared/widgets/folder_avatar.dart';
import '../../shared/widgets/hint_message.dart';
import '../folders/folder_editor_dialog.dart';
import '../notes/edit_note_dialog.dart';
import '../search/search_screen.dart';
import 'date_filter.dart';
import 'widgets/date_filter_bar.dart';
import 'widgets/folder_rail.dart';
import 'widgets/home_app_bar.dart';
import 'widgets/input_bar.dart';
import 'widgets/note_bubble.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// Rough bubble height, used to scroll to a note found by search.
  static const _estimatedBubbleHeight = 80.0;

  final _folderRepo = FolderRepository();
  final _noteRepo = NoteRepository();
  final _backup = BackupService();

  final _inputController = TextEditingController();
  final _scrollController = ScrollController();

  List<Folder> _folders = [];
  List<Note> _notes = [];
  String _selectedFolderId = Folder.inboxId;
  DateFilter _dateFilter = DateFilter.all;
  String? _flashNoteId;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ── Derived state ────────────────────────────────────────

  Folder get _selectedFolder => _folderById(_selectedFolderId) ?? Folder.inbox;

  /// Folder id to give new notes; null when "All" is selected.
  String? get _targetFolderId => _selectedFolderId == Folder.inboxId ? null : _selectedFolderId;

  List<Note> get _visibleNotes => _notes
      .where((n) => _selectedFolderId == Folder.inboxId || n.folderId == _selectedFolderId)
      .where((n) => _dateFilter.matches(n.createdAt))
      .toList();

  Map<String, int> get _noteCounts => {
        for (final f in _folders)
          f.id: f.isInbox ? _notes.length : _notes.where((n) => n.folderId == f.id).length,
      };

  Folder? _folderById(String? id) {
    if (id == null) return null;
    return _folders.firstWhere((f) => f.id == id, orElse: () => Folder.inbox);
  }

  void _reload() {
    setState(() {
      _folders = [Folder.inbox, ..._folderRepo.getAll()];
      _notes = _noteRepo.getAll();
    });
  }

  // ── Creating notes ───────────────────────────────────────

  void _addNote({required NoteType type, String text = '', String? filePath, int? durationMs}) {
    _noteRepo.save(Note(
      id: generateId(),
      type: type,
      text: text,
      filePath: filePath,
      durationMs: durationMs,
      createdAt: DateTime.now(),
      folderId: _targetFolderId,
    ));
    _reload();
    _scrollToBottom();
  }

  void _sendTextNote() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    _inputController.clear();
    _addNote(type: NoteType.text, text: text);
  }

  Future<void> _attachImage(ImageSource source) async {
    final picked = await ImagePicker().pickImage(source: source, imageQuality: 85);
    if (picked == null) return;
    final saved = await AttachmentService.importFile(picked.path, 'images');
    if (saved == null) return;
    _addNote(type: NoteType.image, filePath: saved);
  }

  Future<void> _attachFile() async {
    final result = await FilePicker.platform.pickFiles();
    final picked = result?.files.single;
    if (picked?.path == null) return;
    final saved = await AttachmentService.importFile(picked!.path!, 'files');
    if (saved == null) return;
    _addNote(type: NoteType.file, text: picked.name, filePath: saved);
  }

  Future<void> _saveVoiceNote(String path, int durationMs) async {
    _addNote(type: NoteType.voice, filePath: path, durationMs: durationMs);
  }

  void _showAttachMenu() {
    showActionSheet(context, [
      SheetAction(
        icon: Icons.photo_library_outlined,
        label: 'Photo from gallery',
        onTap: () => _attachImage(ImageSource.gallery),
      ),
      SheetAction(
        icon: Icons.camera_alt_outlined,
        label: 'Take a photo',
        onTap: () => _attachImage(ImageSource.camera),
      ),
      SheetAction(icon: Icons.attach_file, label: 'File (PDF, etc.)', onTap: _attachFile),
    ]);
  }

  // ── Editing notes ────────────────────────────────────────

  void _moveNote(String noteId, String folderId) {
    final note = _noteRepo.getById(noteId);
    if (note == null) return;
    _noteRepo.save(note.inFolder(folderId == Folder.inboxId ? null : folderId));
    _reload();
  }

  Future<void> _editNote(Note note) async {
    final newText = (await EditNoteDialog.show(context, note.text))?.trim();
    if (newText == null || newText.isEmpty || newText == note.text) return;
    // For checklists each line is an item; unchanged lines keep their check.
    _noteRepo.save(note.type == NoteType.checklist ? note.withItemLines(newText) : note.withText(newText));
    _reload();
  }

  void _updateNote(Note updated) {
    _noteRepo.save(updated);
    _reload();
  }

  Future<void> _deleteNote(Note note) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete note?',
      message: 'This cannot be undone.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed) return;
    _noteRepo.delete(note.id);
    _reload();
  }

  void _showNoteMenu(Note note) {
    showActionSheet(context, [
      if (note.isEditable)
        SheetAction(icon: Icons.edit_outlined, label: 'Edit', onTap: () => _editNote(note)),
      if (note.type == NoteType.text)
        SheetAction(
          icon: Icons.checklist,
          label: 'Turn into checklist',
          onTap: () => _updateNote(note.toChecklist()),
        ),
      if (note.type == NoteType.checklist)
        SheetAction(
          icon: Icons.notes,
          label: 'Turn back into text',
          onTap: () => _updateNote(note.toText()),
        ),
      SheetAction(
        icon: Icons.drive_file_move_outline,
        label: 'Move to folder',
        onTap: () => _showMovePicker(note),
      ),
      SheetAction(
        icon: Icons.delete_outline,
        label: 'Delete',
        destructive: true,
        onTap: () => _deleteNote(note),
      ),
    ]);
  }

  void _showMovePicker(Note note) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final folder in _folders)
              ListTile(
                leading: FolderAvatar.of(folder),
                title: Text(folder.name),
                onTap: () {
                  _moveNote(note.id, folder.id);
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }

  // ── Folders ──────────────────────────────────────────────

  Future<void> _addOrEditFolder([Folder? folder]) async {
    final result = await FolderEditorDialog.show(context, initial: folder);
    if (result == null) return;
    _folderRepo.save(result);
    _reload();
  }

  Future<void> _deleteFolder(Folder folder) async {
    final count = _notes.where((n) => n.folderId == folder.id).length;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete "${folder.name}"?',
      message: count == 0
          ? 'This folder is empty. Delete it?'
          : '$count note${count == 1 ? "" : "s"} in this folder will be moved to All. '
              'The folder will be deleted.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed) return;

    _noteRepo.unfileAll(folder.id);
    _folderRepo.delete(folder.id);
    if (_selectedFolderId == folder.id) _selectedFolderId = Folder.inboxId;
    _reload();
  }

  void _showFolderMenu(Folder folder) {
    if (folder.isInbox) return; // "All" can't be edited.
    showActionSheet(
      context,
      header: ListTile(
        leading: FolderAvatar.of(folder),
        title: Text(folder.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        dense: true,
      ),
      [
        SheetAction(icon: Icons.edit_outlined, label: 'Edit folder', onTap: () => _addOrEditFolder(folder)),
        SheetAction(
          icon: Icons.delete_outline,
          label: 'Delete folder',
          destructive: true,
          onTap: () => _deleteFolder(folder),
        ),
      ],
    );
  }

  // ── Backup ───────────────────────────────────────────────

  Future<void> _exportBackup() async {
    try {
      final zipPath = await runWithProgress(context, _backup.export);
      await Share.shareXFiles([XFile(zipPath)], text: 'NoteChat backup', subject: 'NoteChat backup');
    } catch (e) {
      if (mounted) showSnack(context, 'Export failed: $e');
    }
  }

  Future<void> _importBackup() async {
    final picked = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['zip']);
    final zipPath = picked?.files.single.path;
    if (zipPath == null || !mounted) return;

    final confirmed = await showConfirmDialog(
      context,
      title: 'Restore backup?',
      message: "This will add the backup's notes and folders to your current data. "
          'Items with matching IDs will be overwritten by the backup. '
          'Your existing notes will not be deleted.',
      confirmLabel: 'Restore',
    );
    if (!confirmed || !mounted) return;

    try {
      final result = await runWithProgress(context, () => _backup.import(zipPath));
      _reload();
      if (mounted) showSnack(context, 'Restored ${result.notes} notes and ${result.folders} folders');
    } catch (e) {
      if (mounted) showSnack(context, 'Restore failed: $e');
    }
  }

  // ── Search & scrolling ───────────────────────────────────

  Future<void> _openSearch() async {
    final found = await Navigator.of(context).push<Note>(
      MaterialPageRoute(builder: (_) => SearchScreen(notes: _notes, folderResolver: _folderById)),
    );
    if (found == null) return;

    setState(() {
      _selectedFolderId = found.folderId ?? Folder.inboxId;
      _dateFilter = DateFilter.all;
      _flashNoteId = found.id;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToNote(found.id));
  }

  void _scrollToNote(String noteId) {
    final index = _visibleNotes.indexWhere((n) => n.id == noteId);
    if (index == -1 || !_scrollController.hasClients) return;

    final target = (index * _estimatedBubbleHeight).clamp(0.0, _scrollController.position.maxScrollExtent);
    _scrollController.animateTo(target, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _flashNoteId = null);
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  // ── Build ────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final folder = _selectedFolder;
    final notes = _visibleNotes;

    return Scaffold(
      appBar: HomeAppBar(
        folder: folder,
        noteCount: notes.length,
        onSearch: _openSearch,
        onExportBackup: _exportBackup,
        onImportBackup: _importBackup,
      ),
      body: Column(children: [
        DateFilterBar(current: _dateFilter, onChanged: (f) => setState(() => _dateFilter = f)),
        Expanded(
          child: Row(children: [
            FolderRail(
              folders: _folders,
              selectedFolderId: _selectedFolderId,
              noteCounts: _noteCounts,
              onSelect: (id) => setState(() => _selectedFolderId = id),
              onNoteDropped: _moveNote,
              onAddFolder: _addOrEditFolder,
              onLongPressFolder: _showFolderMenu,
            ),
            Expanded(
              child: Column(children: [
                Expanded(child: notes.isEmpty ? _buildEmptyState(folder) : _buildNoteList(notes)),
                InputBar(
                  controller: _inputController,
                  onSendText: _sendTextNote,
                  onAttach: _showAttachMenu,
                  onVoiceRecorded: _saveVoiceNote,
                ),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _buildNoteList(List<Note> notes) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(12),
      itemCount: notes.length,
      itemBuilder: (context, i) {
        final note = notes[i];
        return NoteBubble(
          note: note,
          folder: _folderById(note.folderId),
          flash: note.id == _flashNoteId,
          onMenu: () => _showNoteMenu(note),
          onToggleItem: (i) => _updateNote(note.toggleItem(i)),
        );
      },
    );
  }

  Widget _buildEmptyState(Folder folder) => HintMessage(
        icon: Icons.chat_bubble_outline,
        iconSize: 40,
        message: 'No notes in ${folder.name} yet',
        detail: 'Type below, attach a file, or tap mic to record',
      );
}
