import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My To-Do List',
      theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
      home: const TodoPage(),
    );
  }
}

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final TextEditingController controller = TextEditingController();

  final CollectionReference todos = FirebaseFirestore.instance.collection(
    'todos',
  );

  // Menambahkan To-Do
  Future<void> tambahTodo() async {
    String title = controller.text.trim();

    if (title.isEmpty) return;

    await todos.add({'title': title, 'isDone': false});

    controller.clear();
  }

  // Menghapus To-Do
  Future<void> hapusTodo(String id) async {
    await todos.doc(id).delete();
  }

  // Mengubah status To-Do
  Future<void> ubahStatus(String id, bool status) async {
    await todos.doc(id).update({'isDone': status});
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My To-Do List'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            // Input To-Do
            TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'Masukkan kegiatan...',
                prefixIcon: const Icon(Icons.edit),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.add_circle, color: Colors.blue),
                  onPressed: tambahTodo,
                ),
              ),
              onSubmitted: (_) => tambahTodo(),
            ),

            const SizedBox(height: 20),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Daftar Kegiatan',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 10),

            // Menampilkan data dari Firestore
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: todos.snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(child: Text('Terjadi kesalahan'));
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final documents = snapshot.data!.docs;

                  if (documents.isEmpty) {
                    return const Center(
                      child: Text(
                        'Belum ada kegiatan.',
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: documents.length,
                    itemBuilder: (context, index) {
                      final data =
                          documents[index].data() as Map<String, dynamic>;

                      final id = documents[index].id;
                      final title = data['title'] ?? '';
                      final isDone = data['isDone'] ?? false;

                      return Card(
                        child: ListTile(
                          leading: Checkbox(
                            value: isDone,
                            onChanged: (value) {
                              ubahStatus(id, value ?? false);
                            },
                          ),

                          title: Text(
                            title,
                            style: TextStyle(
                              decoration: isDone
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              color: isDone ? Colors.grey : Colors.black,
                            ),
                          ),

                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              hapusTodo(id);
                            },
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
