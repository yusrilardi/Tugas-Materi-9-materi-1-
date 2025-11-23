import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/todo.dart';

class TodoController extends GetxController {
  var todos = <Todo>[].obs;
  var filter = "all".obs; // all, done, undone

  @override
  void onInit() {
    loadTodos();
    super.onInit();
  }

  // Load data dari SharedPreferences
  Future<void> loadTodos() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? jsonString = prefs.getString("todos");

    if (jsonString != null) {
      List decoded = jsonDecode(jsonString);
      todos.value = decoded.map((e) => Todo.fromJson(e)).toList();
    }
  }

  // Simpan data ke SharedPreferences
  Future<void> saveTodos() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String jsonString =
        jsonEncode(todos.map((e) => e.toJson()).toList());
    await prefs.setString("todos", jsonString);
  }

  // Tambah todo
  void addTodo(String title) {
    todos.add(Todo(title: title));
    saveTodos();
  }

  // Hapus todo
  void deleteTodo(int index) {
    todos.removeAt(index);
    saveTodos();
  }

  // Update status selesai / belum
  void toggleDone(int index) {
    todos[index].isDone = !todos[index].isDone;
    todos.refresh();
    saveTodos();
  }

  // Edit todo
  void editTodo(int index, String newTitle) {
    todos[index].title = newTitle;
    todos.refresh();
    saveTodos();
  }

  // Filter
  List<Todo> get filteredTodos {
    if (filter.value == "done") {
      return todos.where((t) => t.isDone).toList();
    } else if (filter.value == "undone") {
      return todos.where((t) => !t.isDone).toList();
    }
    return todos;
  }
}
