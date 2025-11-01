import 'dart:io';
import 'dart:math';

String repeatString(String str, int times) {
  return List.filled(times, str).join('');
}

class TicTacToe {
  late List<List<String>> board;
  late int size;
  String currentPlayer = 'X';
  String gameMode = 'human';
  Random random = Random();

  TicTacToe(int boardSize) {
    size = boardSize;
    board = List.generate(size, (i) => List.generate(size, (j) => ' '));
  }

  void displayBoard() {
    print('\n${repeatString('=', size * 4 + 1)}');
    for (int i = 0; i < size; i++) {
      String row = '|';
      for (int j = 0; j < size; j++) {
        row += ' ${board[i][j]} |';
      }
      print(row);
      if (i < size - 1) {
        print('|${repeatString('---|', size)}');
      }
    }
    print(repeatString('=', size * 4 + 1));
  }

  bool checkWin() {
    for (int i = 0; i < size; i++) {
      if (board[i][0] != ' ' && board[i].every((cell) => cell == board[i][0])) {
        return true;
      }
    }

    for (int j = 0; j < size; j++) {
      bool columnWin = true;
      for (int i = 1; i < size; i++) {
        if (board[i][j] != board[0][j] || board[0][j] == ' ') {
          columnWin = false;
          break;
        }
      }
      if (columnWin) return true;
    }

    bool mainDiagonalWin = true;
    for (int i = 1; i < size; i++) {
      if (board[i][i] != board[0][0] || board[0][0] == ' ') {
        mainDiagonalWin = false;
        break;
      }
    }
    if (mainDiagonalWin) return true;

    bool antiDiagonalWin = true;
    for (int i = 1; i < size; i++) {
      if (board[i][size - 1 - i] != board[0][size - 1] ||
          board[0][size - 1] == ' ') {
        antiDiagonalWin = false;
        break;
      }
    }
    if (antiDiagonalWin) return true;

    return false;
  }

  bool checkDraw() {
    for (int i = 0; i < size; i++) {
      for (int j = 0; j < size; j++) {
        if (board[i][j] == ' ') {
          return false;
        }
      }
    }
    return true;
  }

  bool makeMove(int row, int col) {
    if (row < 0 ||
        row >= size ||
        col < 0 ||
        col >= size ||
        board[row][col] != ' ') {
      return false;
    }
    board[row][col] = currentPlayer;
    return true;
  }

  void switchPlayer() {
    currentPlayer = currentPlayer == 'X' ? 'O' : 'X';
  }

  void randomizeFirstPlayer() {
    currentPlayer = random.nextBool() ? 'X' : 'O';
  }

  List<int> getAIMove() {
    for (int i = 0; i < size; i++) {
      for (int j = 0; j < size; j++) {
        if (board[i][j] == ' ') {
          board[i][j] = currentPlayer;
          if (checkWin()) {
            board[i][j] = ' ';
            return [i, j];
          }
          board[i][j] = ' ';
        }
      }
    }

    String opponent = currentPlayer == 'X' ? 'O' : 'X';
    for (int i = 0; i < size; i++) {
      for (int j = 0; j < size; j++) {
        if (board[i][j] == ' ') {
          board[i][j] = opponent;
          if (checkWin()) {
            board[i][j] = ' ';
            return [i, j];
          }
          board[i][j] = ' ';
        }
      }
    }

    int center = size ~/ 2;
    if (board[center][center] == ' ') {
      return [center, center];
    }

    List<List<int>> availableMoves = [];
    for (int i = 0; i < size; i++) {
      for (int j = 0; j < size; j++) {
        if (board[i][j] == ' ') {
          availableMoves.add([i, j]);
        }
      }
    }

    if (availableMoves.isNotEmpty) {
      return availableMoves[random.nextInt(availableMoves.length)];
    }

    return [0, 0];
  }

  void resetGame() {
    board = List.generate(size, (i) => List.generate(size, (j) => ' '));
    randomizeFirstPlayer();
  }
}

void runGame() {
  // Убрали stdout.encoding = utf8; так как это вызывает ошибку "StreamSink is bound to a stream"
  // UTF-8 обычно используется по умолчанию

  print('🎮 Добро пожаловать в игру "Крестики-нолики"! 🎮');

  TicTacToe? game;
  String gameMode = 'human';

  while (true) {
    print('\n${repeatString('=', 50)}');
    print('ГЛАВНОЕ МЕНЮ');
    print(repeatString('=', 50));
    print('1. Начать новую игру');
    print('2. Выбрать режим игры');
    print('0. Выход');
    print(''); // Пустая строка для читаемости

    // Используем print вместо stdout.write + flush чтобы избежать ошибки StreamSink
    print('Выберите действие: ');
    
    try {
      String? choice = stdin.readLineSync();
      
      if (choice == null || choice.isEmpty) {
        print('⚠️ Ошибка: не удалось прочитать ввод.');
        print('💡 Подсказка: Убедитесь, что приложение запущено в терминале, а не в DEBUG CONSOLE.');
        print('   Запустите через: dart run bin/dart_application_1.dart');
        continue;
      }
      
      String trimmedChoice = choice.trim();
      
      // Обработка выбора
      if (trimmedChoice == '1') {
        if (game == null) {
          int? size = getBoardSize();
          if (size != null) {
            game = TicTacToe(size);
            game.gameMode = gameMode;
            playGame(game);
          }
        } else {
          game.resetGame();
          game.gameMode = gameMode;
          playGame(game);
        }
      } else if (trimmedChoice == '2') {
        gameMode = selectGameMode();
        print('✅ Режим игры изменен на: ${gameMode == 'human' ? 'Человек против человека' : 'Человек против ИИ'}');
      } else if (trimmedChoice == '0') {
        print('Спасибо за игру! До свидания! 👋');
        return;
      } else {
        print('❌ Неверный выбор "$trimmedChoice". Попробуйте снова.');
        print('   Доступные варианты: 1, 2, 0');
      }
    } catch (e) {
      print('⚠️ Ошибка при обработке ввода: $e');
      print('💡 Попробуйте запустить приложение в терминале IDE (не в DEBUG CONSOLE).');
    }
  }
}

void main() {
  runGame();
}

int? getBoardSize() {
  while (true) {
    print('\nВведите размер игрового поля (от 3 до 10): ');
    String? input = stdin.readLineSync();

    if (input == null || input.trim().isEmpty) {
      print('Пожалуйста, введите число.');
      continue;
    }

    try {
      int size = int.parse(input.trim());
      if (size >= 3 && size <= 10) {
        return size;
      } else {
        print('Размер поля должен быть от 3 до 10.');
      }
    } catch (e) {
      print('Пожалуйста, введите корректное число.');
    }
  }
}

String selectGameMode() {
  while (true) {
    print('\nВыберите режим игры:');
    print('1. Человек против человека');
    print('2. Человек против ИИ');

    print('Введите номер режима: ');
    String? choice = stdin.readLineSync();

    String trimmedChoice = choice?.trim() ?? '';
    switch (trimmedChoice) {
      case '1':
        return 'human';
      case '2':
        return 'ai';
      default:
        print('Неверный выбор "$trimmedChoice". Попробуйте снова.');
    }
  }
}

void playGame(TicTacToe game) {
  print('\n🎯 Начинаем новую игру!');
  print('Размер поля: ${game.size}x${game.size}');
  print(
    'Режим: ${game.gameMode == 'human' ? 'Человек против человека' : 'Человек против ИИ'}',
  );
  print('Первый ход делает игрок: ${game.currentPlayer}');

  while (true) {
    game.displayBoard();

    if (game.checkWin()) {
      game.switchPlayer();
      print('\n🎉 Поздравляем! Игрок ${game.currentPlayer} победил! 🎉');
      break;
    }

    if (game.checkDraw()) {
      print('\n🤝 Ничья! Игра завершена вничью! 🤝');
      break;
    }

    print('\nХод игрока: ${game.currentPlayer}');

    if (game.gameMode == 'ai' && game.currentPlayer == 'O') {
      print('ИИ думает...');
      List<int> aiMove = game.getAIMove();
      game.makeMove(aiMove[0], aiMove[1]);
      print('ИИ сделал ход: ${aiMove[0] + 1}, ${aiMove[1] + 1}');
    } else {
      List<int>? move = getPlayerMove(game.size);
      if (move != null) {
        if (game.makeMove(move[0], move[1])) {
          print('Ход принят!');
        } else {
          print('Неверный ход! Попробуйте снова.');
          continue;
        }
      } else {
        print('Неверный ввод! Попробуйте снова.');
        continue;
      }
    }

    game.switchPlayer();
  }

  game.displayBoard();

  print('\n${repeatString('=', 30)}');
  print('Хотите сыграть еще раз? (y/n): ');
  String? playAgain = stdin.readLineSync();

  if (playAgain?.toLowerCase().trim() == 'y' ||
      playAgain?.toLowerCase().trim() == 'yes') {
    game.resetGame();
    game.gameMode = game.gameMode;
    playGame(game);
  }
}

List<int>? getPlayerMove(int boardSize) {
  while (true) {
    print('Введите координаты хода (строка столбец, например: 1 2): ');
    String? input = stdin.readLineSync();

    if (input == null || input.trim().isEmpty) {
      print('Пожалуйста, введите координаты.');
      continue;
    }

    List<String> coords = input.trim().split(' ');
    if (coords.length != 2) {
      print('Введите две координаты через пробел.');
      continue;
    }

    try {
      int row = int.parse(coords[0]) - 1;
      int col = int.parse(coords[1]) - 1;

      if (row >= 0 && row < boardSize && col >= 0 && col < boardSize) {
        return [row, col];
      } else {
        print('Координаты должны быть от 1 до $boardSize.');
      }
    } catch (e) {
      print('Пожалуйста, введите корректные числа.');
    }
  }
}
