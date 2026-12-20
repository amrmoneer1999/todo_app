import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'task.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('tasks');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      home: const TasksPage(),
    );
  }
}

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});
  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  @override
  Widget build(BuildContext context) {
    final box = Hive.box('tasks');

    return Scaffold(
      appBar: AppBar(title: const Text('My Tasks')),
      body: box.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.task_outlined, size: 80, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('No tasks yet', style: TextStyle(fontSize: 18)),
                  Text('Tap + to add your first task'),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: box.length,
              itemBuilder: (context, index) {
                final task = Task.fromMap(box.getAt(index));
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: Checkbox(
                      value: task.done,
                      onChanged: (v) {
                        box.putAt(index, Task(
                          title: task.title,
                          description: task.description,
                          dateTime: task.dateTime,
                          done: v ?? false,
                        ).toMap());
                        setState(() {});
                      },
                    ),
                    title: Text(
                      task.title,
                      style: TextStyle(
                        decoration: task.done
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (task.description.isNotEmpty)
                          Text(task.description),
                        if (task.dateTime != null)
                          Text(
                            '${task.dateTime!.day}/${task.dateTime!.month}  ${task.dateTime!.hour}:${task.dateTime!.minute.toString().padLeft(2, '0')}',
                            style: const TextStyle(color: Colors.teal),
                          ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _showForm(context, box, index: index, old: task),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            final ok = await showDialog<bool>(
                              context: context,
                              builder: (c) => AlertDialog(
                                title: const Text('Delete?'),
                                content: Text('Delete "${task.title}"?'),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                                  TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
                                ],
                              ),
                            );
                            if (ok == true) {
                              box.deleteAt(index);
                              setState(() {});
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(context, box),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showForm(BuildContext context, Box box, {int? index, Task? old}) {
    final titleC = TextEditingController(text: old?.title ?? '');
    final descC = TextEditingController(text: old?.description ?? '');
    DateTime? picked = old?.dateTime;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (c) => Padding(
        padding: EdgeInsets.only(
          left: 16, right: 16, top: 16,
          bottom: MediaQuery.of(c).viewInsets.bottom + 16,
        ),
        child: StatefulBuilder(
          builder: (c, setSheetState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(index == null ? 'Add Task' : 'Edit Task',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextField(
                controller: titleC,
                decoration: const InputDecoration(labelText: 'Title *', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descC,
                decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(picked == null
                        ? 'No date picked'
                        : '${picked!.day}/${picked!.month}  ${picked!.hour}:${picked!.minute}'),
                  ),
                  TextButton(
                    onPressed: () async {
                      final d = await showDatePicker(
                        context: c,
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2030),
                        initialDate: DateTime.now(),
                      );
                      if (d == null) return;
                      final t = await showTimePicker(context: c, initialTime: TimeOfDay.now());
                      if (t == null) return;
                      setSheetState(() {
                        picked = DateTime(d.year, d.month, d.day, t.hour, t.minute);
                      });
                    },
                    child: const Text('Pick Date & Time'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(c),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (titleC.text.trim().isEmpty) return;
                        final task = Task(
                          title: titleC.text.trim(),
                          description: descC.text.trim(),
                          dateTime: picked,
                          done: old?.done ?? false,
                        );
                        if (index == null) {
                          box.add(task.toMap());
                        } else {
                          box.putAt(index, task.toMap());
                        }
                        Navigator.pop(c);
                        setState(() {});
                      },
                      child: const Text('Save'),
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
// 
