import 'dart:async';

import 'package:args/command_runner.dart';
import 'package:fft_games_lib/fosteroes/region.dart';
import 'package:fft_games_lib/fosteroes/puzzle.dart';
import 'package:fft_games_lib/fosteroes/puzzle_gen.dart';
import 'package:fft_games_lib/fosteroes/solve.dart';
import 'package:intl/intl.dart';
import 'package:logging/logging.dart';

import 'fetch_nyt_puzzles.dart';

final dateFormat = DateFormat('yyyy-MM-dd');

class FosteroesUtil extends CommandRunner<bool> {
  FosteroesUtil() : super('fosteroes', 'Command-line utils for the Fosteroes game') {
    addCommand(SolveCommand());
  }
}

class SolveCommand extends Command<bool> {
  @override
  String get name => 'solve';

  @override
  String get description => 'Solves a Fosteroes or NYT Pips puzzle';

  SolveCommand() {
    argParser.addOption(
      'date',
      abbr: 'd',
      defaultsTo: dateFormat.format(DateTime.now()),
      help: 'Date to fetch puzzles for (default = today)',
    );
    argParser.addOption('seed', abbr: 's', help: 'Seed to use for autogen puzzles');
    argParser.addOption(
      'difficulty',
      abbr: 'f',
      defaultsTo: PuzzleDifficulty.easy.name,
      allowed: PuzzleDifficulty.values.map((e) => e.name),
      help: 'Puzzle difficulty (default = easy)',
    );
    argParser.addFlag(
      'nyt',
      abbr: 'n',
      defaultsTo: false,
      help: 'Fetch the NYT puzzle for provided date (instead of the Fosteroes generated puzzle)',
    );
  }

  @override
  FutureOr<bool>? run() async {
    Logger.root.onRecord.listen((record) {
      // ignore: avoid_print
      print(record.message);
    });
    final log = Logger.root;

    if (argResults == null) {
      log.severe("Error: Unable to parse options");
      return false;
    }

    final seed = int.tryParse(argResults!.option('seed') ?? "");
    final diff = PuzzleDifficulty.values.firstWhere((e) => e.name == argResults!.option('difficulty'));
    final date = DateTime.parse(argResults!.option('date')!);
    final doNyt = argResults!.flag('nyt');

    if (seed != null && doNyt) {
      log.severe("Error: NYT puzzles require a date, not a seed.");
      return false;
    }

    final puzzle = seed != null
        ? puzzleFromSeed(seed, diff)
        : (doNyt ? (await fetchNYTPuzzles(date))[diff]! : puzzleFromDate(date, diff));

    log.info(
      "Fetched ${doNyt ? 'NYT' : 'Fosteroes'} ${seed != null ? 'autogen #$seed' : dateFormat.format(date)} ${diff.name}",
    );

    final sw = Stopwatch()..start();
    final pips = solve(puzzle);
    final elapsed = sw.elapsed;

    if (pips != null) {
      log.info("Solved in $elapsed");
      log.info(
        List.generate(
          puzzle.field.bounds.height,
          (y) => List.generate(puzzle.field.bounds.width, (x) => pips[Cell(x, y)]?.toString() ?? '.'),
        ).map((r) => r.join('')).join('\n'),
      );
    } else {
      log.warning("No solution found");
      return false;
    }

    return true;
  }
}

/// Fosteroes autogen puzzle from seed
Puzzle puzzleFromSeed(int seed, [PuzzleDifficulty diff = PuzzleDifficulty.easy]) =>
    PuzzleGenerator(diff, seed).generate();

/// Fosteroes puzzle for date
Puzzle puzzleFromDate(DateTime dt, [PuzzleDifficulty diff = PuzzleDifficulty.easy]) =>
    puzzleFromSeed(int.parse(dt.toString().split(' ').first.split('-').join()), diff);

void main(List<String> args) async => await FosteroesUtil().run(args);
