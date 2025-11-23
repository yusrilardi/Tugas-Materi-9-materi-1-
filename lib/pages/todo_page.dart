import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/todo_controller.dart';

class TodoPage extends StatelessWidget {
  final TodoController c = Get.put(TodoController());
  final TextEditingController inputController = TextEditingController();

  TodoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Todo List App"),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              c.filter.value = value;
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: "all", child: Text("Semua")),
              const PopupMenuItem(value: "done", child: Text("Selesai")),
              const PopupMenuItem(value: "undone", child: Text("Belum Selesai")),
            ],
          )
        ],
      ),

      body: Column(
        children: [
          // Input Tambah Todo
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: inputController,
                    decoration:
                        const InputDecoration(labelText: "Tambah Todo..."),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () {
                    if (inputController.text.isNotEmpty) {
                      c.addTodo(inputController.text);
                      inputController.clear();
                    }
                  },
                )
              ],
            ),
          ),

          // LIST TODO
          Expanded(
            child: Obx(() {
              var list = c.filteredTodos;

              return ListView.builder(
                itemCount: list.length,
                itemBuilder: (_, index) {
                  final todo = list[index];

                  // Cari index asli dalam todos asli
                  final realIndex = c.todos.indexOf(todo);

                  return ListTile(
                    leading: Checkbox(
                      value: todo.isDone,
                      onChanged: (v) => c.toggleDone(realIndex),
                    ),
                    title: Text(
                      todo.title,
                      style: TextStyle(
                        decoration: todo.isDone
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // EDIT BUTTON
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () {
                            TextEditingController editCtrl =
                                TextEditingController(text: todo.title);

                            Get.defaultDialog(
                              title: "Edit Todo",
                              content: TextField(controller: editCtrl),
                              confirm: ElevatedButton(
                                onPressed: () {
                                  c.editTodo(realIndex, editCtrl.text);
                                  Get.back();
                                },
                                child: const Text("Simpan"),
                              ),
                            );
                          },
                        ),

                        // DELETE BUTTON
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => c.deleteTodo(realIndex),
                        ),
                      ],
                    ),
                  );
                },
              );
            }),
          )
        ],
      ),
    );
  }
}
