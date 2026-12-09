import 'package:flutter/material.dart';

import '../../data/models/folder.dart';
import '../../data/models/note.dart';
import '../../shared/widgets/hint_message.dart';
import 'widgets/search_result_tile.dart';

/// Full-text search over all notes. Pops the tapped [Note].
class SearchScreen extends StatefulWidget {
  final List<Note> notes;
  final Folder? Function(String? folderId) folderResolver;

  const SearchScreen({super.key, required this.notes, required this.folderResolver});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusNode.requestFocus());
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// Matching notes, newest first.
  List<Note> get _results {
    if (_query.trim().isEmpty) return [];
    final q = _query.toLowerCase();
    return widget.notes.where((n) => n.text.toLowerCase().contains(q)).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  void _clear() {
    _controller.clear();
    setState(() => _query = '');
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: TextField(
          controller: _controller,
          focusNode: _focusNode,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Search your notes…',
            hintStyle: TextStyle(color: Colors.grey.shade500),
            border: InputBorder.none,
          ),
          style: const TextStyle(fontSize: 16, color: Colors.black87),
          onChanged: (v) => setState(() => _query = v),
        ),
        actions: [
          if (_query.isNotEmpty)
            IconButton(icon: Icon(Icons.close, color: Colors.grey.shade600), onPressed: _clear),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_query.trim().isEmpty) {
      return _hint(Icons.search, 'Type to search across all folders');
    }
    final results = _results;
    if (results.isEmpty) {
      return _hint(Icons.search_off, 'No notes match "$_query"');
    }
    return ListView.separated(
      itemCount: results.length,
      separatorBuilder: (_, _) => Divider(height: 1, color: Colors.grey.shade100),
      itemBuilder: (context, i) {
        final note = results[i];
        return SearchResultTile(
          note: note,
          folder: widget.folderResolver(note.folderId),
          query: _query,
          onTap: () => Navigator.pop(context, note),
        );
      },
    );
  }

  Widget _hint(IconData icon, String message) =>
      HintMessage(icon: icon, message: message, iconColor: Colors.grey.shade300);
}
