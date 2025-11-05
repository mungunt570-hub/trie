import 'dart:math';
import 'dart:io';


class TrieNode {
  final Map<String, TrieNode> children = {};
  bool isEndOfWord = false;
}

class Trie {
  TrieNode root = TrieNode();

  void insert(String word) {
    TrieNode currentNode = root;
    for (int i = 0; i < word.length; i++) {
      final letter = word[i];
      if (!currentNode.children.containsKey(letter)) {
        currentNode.children[letter] = TrieNode();
      }
      currentNode = currentNode.children[letter]!;
    }
    currentNode.isEndOfWord = true;
  }

  bool search(String word) {
    TrieNode currentNode = root;
    for (int i = 0; i < word.length; i++) {
      final letter = word[i];
      if (!currentNode.children.containsKey(letter)) {
        return false;
      }
      currentNode = currentNode.children[letter]!;
    }
    return currentNode.isEndOfWord;
  }

  bool isPrefix(String prefix) {
    TrieNode currentNode = root;
    for (int i = 0; i < prefix.length; i++) {
      final letter = prefix[i];
      if (!currentNode.children.containsKey(letter)) {
        return false;
      }
      currentNode = currentNode.children[letter]!;
    }
    return true;
  }
}


void loadWordsFromFile(Trie trie, String filePath) {
  final file = File(filePath);
  if (!file.existsSync()) {
    print('Word list not found at "$filePath".');
    print('Please make sure the file exists and path is correct.');
    exit(1);
  }

  final lines = file.readAsLinesSync();
  int count = 0;

  for (final word in lines) {
    final clean = word.trim().toLowerCase();
    if (clean.isNotEmpty) {
      trie.insert(clean);
      count++;
    }
  }

  print('Loaded $count words from $filePath');
}


List<List<String>> generateGrid(int size) {
  final random = Random();
  const letters = 'abcdefghijklmnopqrstuvwxyz';
  return List.generate(size, (_) =>
    List.generate(size, (_) => letters[random.nextInt(letters.length)]));
}

void printGrid(List<List<String>> grid) {
  for (var row in grid) {
    print(row.join(' '));
  }
}

// ---------------- BOGGLE SOLVER ----------------

final directions = [
  [-1, -1], [-1, 0], [-1, 1],
  [0, -1],          [0, 1],
  [1, -1], [1, 0], [1, 1]
];

Set<String> findWords(List<List<String>> grid, Trie trie) {
  final Set<String> foundWords = {};
  final int size = grid.length;
  final visited = List.generate(size, (_) => List.generate(size, (_) => false));

  void dfs(int i, int j, String currentWord) {
    if (i < 0 || j < 0 || i >= size || j >= size || visited[i][j]) return;

    currentWord += grid[i][j];
    if (!trie.isPrefix(currentWord)) return;

    if (trie.search(currentWord) && currentWord.length > 2) {
      foundWords.add(currentWord);
    }

    visited[i][j] = true;
    for (var dir in directions) {
      dfs(i + dir[0], j + dir[1], currentWord);
    }
    visited[i][j] = false;
  }

  for (int i = 0; i < size; i++) {
    for (int j = 0; j < size; j++) {
      dfs(i, j, "");
    }
  }

  return foundWords;
}



void main() {
  final trie = Trie();

  // Change this path if your word list is in a different location
  const wordListPath = 'assets/mongolian_words.txt';
  loadWordsFromFile(trie, wordListPath);

  // Generate random 6x6 grid
  final grid = generateGrid(6);
  print('\n Random 6x6 Boggle Grid:\n');
  printGrid(grid);

  // Search for words
  print('\n Searching for valid words...');
  final found = findWords(grid, trie);

  print('\n Words found in the grid (${found.length} total):');
  if (found.isEmpty) {
    print('(No words found — maybe random letters didn’t match the list)');
  } else {
    print(found.join(', '));
  }
}
