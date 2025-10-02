import 'dart:io';
import 'dart:math';

void main() {
  _appLoop();
}

void _appLoop() {
  while (true) {
    stdout.writeln('Крестики-нолики');
    stdout.writeln('1 — Игрок против игрока');
    stdout.writeln('2 — Игрок против робота');
    stdout.writeln('3 — Выход');
    stdout.write('Выберите режим: ');
    final choice = stdin.readLineSync()?.trim();

    if (choice == '3' || choice?.toLowerCase() == 'exit') {
      stdout.writeln('Пока-пока!');
      return;
    }
    if (choice != '1' && choice != '2') {
      stdout.writeln('Некорректный выбор. Попробуйте снова.\n');
      continue;
    }

    final n = _askBoardSize();
    final isPvP = (choice == '1');

    while (true) {
      final board = List.generate(n, (_) => List.filled(n, ' '));
      String current = Random().nextBool() ? 'X' : 'O';

      String? robotSymbol;
      if (!isPvP) {
        final playerSymbol = _askPlayerSymbol();
        robotSymbol = (playerSymbol == 'X') ? 'O' : 'X';
        stdout.writeln('Робот играет за $robotSymbol');
      }

      while (true) {
        _printBoard(board);
        if (!isPvP && current == robotSymbol) {
          stdout.writeln('Ход робота ($robotSymbol)...');
          final mv = _robotMove(board);
          board[mv.x][mv.y] = robotSymbol!;
        } else {
          stdout.writeln('Ход игрока $current');
          final move = _askMove(n, board);
          board[move.x][move.y] = current;
        }

        if (_isWin3(board, current)) {
          _printBoard(board);
          if (!isPvP && current == robotSymbol) {
            stdout.writeln('Робот ($current) победил!');
          } else {
            stdout.writeln('Победа игрока $current!');
          }
          break;
        }
        if (_isDraw(board)) {
          _printBoard(board);
          stdout.writeln('Ничья! Поле заполнено.');
          break;
        }
        current = (current == 'X') ? 'O' : 'X';
      }

      if (!_askYesNo('Сыграть ещё раз в этом же режиме и размере поля? (y/n): ')) {
        stdout.writeln('Возврат в главное меню...\n');
        break;
      }
    }
  }
}

int _askBoardSize() {
  while (true) {
    stdout.write('Введите размер поля (минимум 3): ');
    final line = stdin.readLineSync();
    if (line == null) continue;
    final n = int.tryParse(line.trim());
    if (n != null && n >= 3) return n;
    stdout.writeln('Некорректный ввод. Попробуйте снова.');
  }
}

String _askPlayerSymbol() {
  while (true) {
    stdout.write('Выберите свой символ (X/O): ');
    final s = stdin.readLineSync();
    if (s == null) continue;
    final v = s.trim().toUpperCase();
    if (v == 'X' || v == 'O') return v;
    stdout.writeln('Введите X или O.');
  }
}

bool _askYesNo(String prompt) {
  while (true) {
    stdout.write(prompt);
    final s = stdin.readLineSync();
    if (s == null) continue;
    final v = s.trim().toLowerCase();
    if (v == 'y' || v == 'yes' || v == 'д' || v == 'да') return true;
    if (v == 'n' || v == 'no' || v == 'н' || v == 'нет') return false;
    stdout.writeln('Ответьте "y/yes/д/да" или "n/no/н/нет".');
  }
}

Point<int> _askMove(int n, List<List<String>> board) {
  while (true) {
    stdout.write('Введите ход (строка столбец), числа от 1 до $n: ');
    final line = stdin.readLineSync();
    if (line == null) continue;

    final parts = line.split(RegExp(r'[ ,;]')).where((p) => p.isNotEmpty).toList();
    if (parts.length != 2) {
      stdout.writeln('Введите два числа: строка и столбец.');
      continue;
    }
    final r = int.tryParse(parts[0]);
    final c = int.tryParse(parts[1]);
    if (r == null || c == null) {
      stdout.writeln('Нужны целые числа.');
      continue;
    }
    if (r < 1 || r > n || c < 1 || c > n) {
      stdout.writeln('Числа вне диапазона 1..$n.');
      continue;
    }
    final rr = r - 1, cc = c - 1;
    if (board[rr][cc] != ' ') {
      stdout.writeln('Клетка уже занята. Выберите другую.');
      continue;
    }
    return Point(rr, cc);
  }
}

void _printBoard(List<List<String>> board) {
  final n = board.length;
  stdout.writeln('');
  
  stdout.write('   ');
  for (int j = 0; j < n; j++) {
    stdout.write('${j + 1} ');
  }
  stdout.writeln('');

  for (int i = 0; i < n; i++) {
    stdout.write('${i + 1}  ');
    for (int j = 0; j < n; j++) {
      final cell = board[i][j] == ' ' ? '.' : board[i][j];
      stdout.write('$cell ');
    }
    stdout.writeln('');
  }
  stdout.writeln('');
}


bool _isDraw(List<List<String>> board) {
  for (final row in board) {
    for (final cell in row) {
      if (cell == ' ') return false;
    }
  }
  return true;
}

bool _isWin3(List<List<String>> board, String p) {
  final n = board.length;
  const k = 3; 

  for (int i = 0; i < n; i++) {
    for (int j = 0; j <= n - k; j++) {
      if (board[i][j] == p && board[i][j + 1] == p && board[i][j + 2] == p) {
        return true;
      }
    }
  }
  for (int j = 0; j < n; j++) {
    for (int i = 0; i <= n - k; i++) {
      if (board[i][j] == p && board[i + 1][j] == p && board[i + 2][j] == p) {
        return true;
      }
    }
  }
  for (int i = 0; i <= n - k; i++) {
    for (int j = 0; j <= n - k; j++) {
      if (board[i][j] == p && board[i + 1][j + 1] == p && board[i + 2][j + 2] == p) {
        return true;
      }
    }
  }
  for (int i = 0; i <= n - k; i++) {
    for (int j = k - 1; j < n; j++) {
      if (board[i][j] == p && board[i + 1][j - 1] == p && board[i + 2][j - 2] == p) {
        return true;
      }
    }
  }
  return false;
}

Point<int> _robotMove(List<List<String>> board) {
  final n = board.length;
  final rand = Random();
  final free = <Point<int>>[];
  for (int i = 0; i < n; i++) {
    for (int j = 0; j < n; j++) {
      if (board[i][j] == ' ') free.add(Point(i, j));
    }
  }
  return free[rand.nextInt(free.length)];
}
