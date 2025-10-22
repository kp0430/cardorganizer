import 'package:flutter/material.dart';
import 'folder.dart';
import 'folder_repository.dart';

class FoldersScreen extends StatefulWidget {
  const FoldersScreen({super.key});

  @override
  State<FoldersScreen> createState() => _FoldersScreenState();
}

class _FoldersScreenState extends State<FoldersScreen> {
  final FolderRepository _folderRepository = FolderRepository();
  List<Folder> _folders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchFolders();
  }

  Future<void> _fetchFolders() async {
    setState(() { _isLoading = true; });
    final folders = await _folderRepository.getAllFolders();
    setState(() {
      _folders = folders;
      _isLoading = false;
    });
  }

  Future<void> _deleteFolder(int folderId) async {
    await _folderRepository.deleteFolder(folderId);
    _fetchFolders(); 
  }

  Future<void> _showDeleteConfirmationDialog(int folderId, String folderName) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Folder'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Are you sure you want to delete the "$folderName" folder and all its cards?'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop(); 
              },
            ),
            TextButton(
              child: const Text('Delete'),
              onPressed: () async {
                await _deleteFolder(folderId);
                Navigator.of(context).pop(); 
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final hasWarning = _folders.any((f) => f.cardCount < 3);

    return Scaffold(
      appBar: AppBar(title: const Text('Card Organizer Folders')),
      body: Column(
        children: [
          if (hasWarning)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text(
                'Warning: Some folders have fewer than 3 cards.',
                style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
              ),
            ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16.0),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16.0,
                mainAxisSpacing: 16.0,
                childAspectRatio: 0.8,
              ),
              itemCount: _folders.length,
              itemBuilder: (context, index) {
                final folder = _folders[index];
                return Card(
                  elevation: 4,
                  child: Stack(
                    alignment: Alignment.topRight,
                    children: [
                      InkWell(
                        onTap: () {
                        },
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            folder.previewImage != null
                                ? Image.network(
                                    folder.previewImage!,
                                    height: 100,
                                    width: 100,
                                    fit: BoxFit.cover,
                                  )
                                : const Icon(Icons.folder, size: 80, color: Colors.blue),
                            const SizedBox(height: 8),
                            Text(folder.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            Text('${folder.cardCount} Cards', style: TextStyle(color: folder.cardCount < 3 ? Colors.red : Colors.green)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _showDeleteConfirmationDialog(folder.id!, folder.name),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}