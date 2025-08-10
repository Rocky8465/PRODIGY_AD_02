import 'package:flutter/material.dart';
import 'package:todolist/models/todo.dart';
import 'package:todolist/widgets/todo_input.dart';
import 'package:todolist/widgets/todo_item_tile.dart';

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final List<Todo> _todos = <Todo>[];
  String _filter = 'all'; // all | active | completed

  void _addTodo(String title) {
    setState(() {
      _todos.add(
        Todo(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: title,
        ),
      );
    });
  }

  void _toggleTodo(String id, bool isCompleted) {
    setState(() {
      final index = _todos.indexWhere((t) => t.id == id);
      if (index != -1) {
        _todos[index] = _todos[index].copyWith(isCompleted: isCompleted);
      }
    });
  }

  void _deleteTodo(String id) {
    setState(() {
      _todos.removeWhere((t) => t.id == id);
    });
  }

  Iterable<Todo> get _visibleTodos {
    switch (_filter) {
      case 'active':
        return _todos.where((t) => !t.isCompleted);
      case 'completed':
        return _todos.where((t) => t.isCompleted);
      default:
        return _todos;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('ToDo'),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [colors.primary.withOpacity(.12), colors.secondary.withOpacity(.08)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'clear_completed') {
                final removed = _todos.where((t) => t.isCompleted).toList();
                setState(() => _todos.removeWhere((t) => t.isCompleted));
                if (removed.isNotEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Cleared ${removed.length} completed task${removed.length > 1 ? 's' : ''}'),
                      action: SnackBarAction(
                        label: 'UNDO',
                        onPressed: () => setState(() => _todos.addAll(removed)),
                      ),
                    ),
                  );
                }
              } else if (value == 'clear_all') {
                final removedAll = List<Todo>.from(_todos);
                setState(() => _todos.clear());
                if (removedAll.isNotEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Cleared all tasks'),
                      action: SnackBarAction(
                        label: 'UNDO',
                        onPressed: () => setState(() => _todos.addAll(removedAll)),
                      ),
                    ),
                  );
                }
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'clear_completed', child: Text('Clear completed')),
              PopupMenuItem(value: 'clear_all', child: Text('Clear all')),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: TodoInput(onSubmit: _addTodo),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'all', label: Text('All'), icon: Icon(Icons.list_alt)),
                    ButtonSegment(value: 'active', label: Text('Active'), icon: Icon(Icons.radio_button_unchecked)),
                    ButtonSegment(value: 'completed', label: Text('Done'), icon: Icon(Icons.check_circle_outline)),
                  ],
                  selected: <String>{_filter},
                  onSelectionChanged: (set) {
                    setState(() => _filter = set.first);
                  },
                ),
                Text('${_todos.where((t) => !t.isCompleted).length} left',
                    style: TextStyle(color: colors.onSurfaceVariant)),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _visibleTodos.isEmpty
                  ? Center(
                      child: Text(
                        'No tasks yet',
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _visibleTodos.length,
                      itemBuilder: (context, index) {
                        final todo = _visibleTodos.elementAt(index);
                        return Dismissible(
                          key: ValueKey(todo.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: colors.errorContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(Icons.delete_outline, color: colors.onErrorContainer),
                          ),
                          onDismissed: (_) {
                            final removed = todo;
                            _deleteTodo(todo.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Deleted "${removed.title}"'),
                                action: SnackBarAction(
                                  label: 'UNDO',
                                  onPressed: () => setState(() => _todos.add(removed)),
                                ),
                              ),
                            );
                          },
                          child: TodoItemTile(
                            todo: todo,
                            onToggle: (v) => _toggleTodo(todo.id, v),
                            onDelete: () {
                              final removed = todo;
                              _deleteTodo(todo.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Deleted "${removed.title}"'),
                                  action: SnackBarAction(
                                    label: 'UNDO',
                                    onPressed: () => setState(() => _todos.add(removed)),
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: _todos.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () {
                setState(() => _todos.removeWhere((t) => t.isCompleted));
              },
              icon: const Icon(Icons.cleaning_services_outlined),
              label: const Text('Clear completed'),
            ),
    );
  }
}


