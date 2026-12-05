import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_config.dart';

class ScoreEntry {
  final String uid;
  final String nickname;
  final int score;
  final int day;
  final bool won;
  const ScoreEntry(this.uid, this.nickname, this.score, this.day, this.won);
}

/// Personal statistics of the signed-in player (stored in their score document).
class PlayerStats {
  final int bestScore;
  final int bestScoreDay;
  final bool bestScoreWon;
  final int games;
  final int wins;
  final int fastestWin; // day count of the quickest win, 0 = no win yet
  final int longestRun; // furthest day reached
  const PlayerStats(
      {this.bestScore = 0,
      this.bestScoreDay = 0,
      this.bestScoreWon = false,
      this.games = 0,
      this.wins = 0,
      this.fastestWin = 0,
      this.longestRun = 0});
}

class OnlineException implements Exception {
  final String message;
  OnlineException(this.message);
  @override
  String toString() => message;
}

/// Email + password accounts and the global score table, talking to Firebase
/// through its REST API (no native Firebase setup needed).
class OnlineService extends ChangeNotifier {
  OnlineService._();
  static final OnlineService instance = OnlineService._();

  static const _kUid = 'online_uid';
  static const _kEmail = 'online_email';
  static const _kNick = 'online_nick';
  static const _kRefresh = 'online_refresh';

  String? uid;
  String? email;
  String? nickname;
  String? _idToken;
  String? _refreshToken;
  DateTime _expiry = DateTime.fromMillisecondsSinceEpoch(0);

  /// A finished run waiting for a login (it is sent right after the player signs in).
  ({int score, int day, bool won})? pending;

  Future<bool> flushPending() async {
    final p = pending;
    if (p == null || !signedIn) return false;
    pending = null;
    return submitScore(score: p.score, day: p.day, won: p.won);
  }

  bool get signedIn => uid != null && _refreshToken != null;
  bool get configured => FirebaseConfig.isConfigured;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    uid = p.getString(_kUid);
    email = p.getString(_kEmail);
    nickname = p.getString(_kNick);
    _refreshToken = p.getString(_kRefresh);
    notifyListeners();
  }

  Future<void> _persist() async {
    final p = await SharedPreferences.getInstance();
    if (signedIn) {
      await p.setString(_kUid, uid!);
      await p.setString(_kEmail, email ?? '');
      await p.setString(_kNick, nickname ?? '');
      await p.setString(_kRefresh, _refreshToken!);
    } else {
      for (final k in [_kUid, _kEmail, _kNick, _kRefresh]) {
        await p.remove(k);
      }
    }
  }

  String _friendly(String code) {
    final c = code.split(' ').first;
    switch (c) {
      case 'EMAIL_EXISTS':
        return 'This username is already taken.';
      case 'INVALID_EMAIL':
        return 'That username is not allowed.';
      case 'WEAK_PASSWORD':
        return 'Password must be at least 6 characters.';
      case 'EMAIL_NOT_FOUND':
      case 'INVALID_PASSWORD':
      case 'INVALID_LOGIN_CREDENTIALS':
        return 'Wrong username or password.';
      case 'TOO_MANY_ATTEMPTS_TRY_LATER':
        return 'Too many attempts. Try again later.';
      case 'USER_DISABLED':
        return 'This account is disabled.';
    }
    return 'Something went wrong ($c).';
  }

  Future<Map<String, dynamic>> _post(String url, Map<String, dynamic> body, {String? bearer}) async {
    if (!configured) throw OnlineException('Online features are not set up yet (see FIREBASE_SETUP.md).');
    try {
      final res = await http
          .post(Uri.parse(url),
              headers: {'Content-Type': 'application/json', if (bearer != null) 'Authorization': 'Bearer $bearer'},
              body: jsonEncode(body))
          .timeout(const Duration(seconds: 12));
      final data = res.body.isEmpty ? <String, dynamic>{} : jsonDecode(res.body);
      if (res.statusCode >= 400) {
        final msg = (data is Map && data['error'] is Map) ? (data['error']['message'] ?? 'ERROR').toString() : 'ERROR';
        throw OnlineException(_friendly(msg));
      }
      return Map<String, dynamic>.from(data as Map);
    } on OnlineException {
      rethrow;
    } on TimeoutException {
      throw OnlineException('No connection. Please try again.');
    } catch (_) {
      throw OnlineException('No connection. Please try again.');
    }
  }

  void _applyAuth(Map<String, dynamic> d) {
    _idToken = d['idToken']?.toString();
    _refreshToken = d['refreshToken']?.toString();
    uid = d['localId']?.toString() ?? uid;
    final secs = int.tryParse(d['expiresIn']?.toString() ?? '') ?? 3600;
    _expiry = DateTime.now().add(Duration(seconds: secs - 60));
  }

  /// Players use a plain username; Firebase wants an email, so one is derived from it.
  static String _mailFor(String username) => '${username.trim().toLowerCase()}@villagemarket.game';

  /// 3-16 letters, digits or underscores.
  static bool validUsername(String u) => RegExp(r'^[A-Za-z0-9_]{3,16}$').hasMatch(u.trim());

  Future<void> signUp(String username, String password) async {
    final mail = _mailFor(username);
    final nick = username.trim();
    final base = 'https://identitytoolkit.googleapis.com/v1/accounts';
    final d = await _post('$base:signUp?key=${FirebaseConfig.apiKey}',
        {'email': mail, 'password': password, 'returnSecureToken': true});
    _applyAuth(d);
    email = mail;
    nickname = nick;
    try {
      await _post('$base:update?key=${FirebaseConfig.apiKey}',
          {'idToken': _idToken, 'displayName': nickname, 'returnSecureToken': false});
    } catch (_) {}
    await _persist();
    notifyListeners();
    unawaited(flushPending());
  }

  Future<void> signIn(String username, String password) async {
    final mail = _mailFor(username);
    final base = 'https://identitytoolkit.googleapis.com/v1/accounts';
    final d = await _post('$base:signInWithPassword?key=${FirebaseConfig.apiKey}',
        {'email': mail, 'password': password, 'returnSecureToken': true});
    _applyAuth(d);
    email = mail;
    final dn = (d['displayName'] ?? '').toString();
    nickname = dn.isNotEmpty ? dn : username.trim();
    await _persist();
    notifyListeners();
    unawaited(flushPending());
  }

  Future<void> signOut() async {
    uid = null;
    email = null;
    nickname = null;
    _idToken = null;
    _refreshToken = null;
    await _persist();
    notifyListeners();
  }

  Future<String?> _token() async {
    if (!signedIn) return null;
    if (_idToken != null && DateTime.now().isBefore(_expiry)) return _idToken;
    try {
      final res = await http.post(
        Uri.parse('https://securetoken.googleapis.com/v1/token?key=${FirebaseConfig.apiKey}'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: 'grant_type=refresh_token&refresh_token=${Uri.encodeQueryComponent(_refreshToken!)}',
      ).timeout(const Duration(seconds: 12));
      if (res.statusCode >= 400) return null;
      final d = jsonDecode(res.body) as Map;
      _idToken = d['id_token']?.toString();
      _refreshToken = d['refresh_token']?.toString() ?? _refreshToken;
      _expiry = DateTime.now().add(Duration(seconds: (int.tryParse('${d['expires_in']}') ?? 3600) - 60));
      await _persist();
      return _idToken;
    } catch (_) {
      return null;
    }
  }

  /// Score used for the table: a win beats any loss, faster wins and more cash score higher.
  static int computeScore({required bool won, required int day, required double cash, required double revenue, int knockouts = 0}) {
    final c = cash < 0 ? 0 : cash;
    if (won) {
      return (100000 - day * 2500 + c - knockouts * 1500).round().clamp(1, 1 << 30).toInt();
    }
    return (day * 200 + revenue * 0.1 - knockouts * 40).round().clamp(0, 49999).toInt();
  }

  String get _docs =>
      'https://firestore.googleapis.com/v1/projects/${FirebaseConfig.projectId}/databases/(default)/documents';

  static int _i(Map f, String k) => int.tryParse('${f[k]?['integerValue'] ?? 0}') ?? 0;

  static PlayerStats _statsFrom(Map f) {
    final best = _i(f, 'score');
    final won = f['won']?['booleanValue'] == true;
    final day = _i(f, 'day');
    final games = _i(f, 'games');
    final wins = _i(f, 'wins');
    final fastest = _i(f, 'fastestWin');
    final maxDay = _i(f, 'maxDay');
    return PlayerStats(
      bestScore: best,
      bestScoreDay: day,
      bestScoreWon: won,
      // documents saved before the stats existed only know about the best run
      games: games > 0 ? games : (best > 0 ? 1 : 0),
      wins: games > 0 ? wins : (won ? 1 : 0),
      fastestWin: games > 0 ? fastest : (won ? day : 0),
      longestRun: maxDay > 0 ? maxDay : day,
    );
  }

  /// The signed-in player's own statistics (null when offline / no games yet).
  Future<PlayerStats?> fetchMyStats() async {
    final tok = await _token();
    if (tok == null || uid == null) return null;
    try {
      final res = await http
          .get(Uri.parse('$_docs/scores/$uid'), headers: {'Authorization': 'Bearer $tok'})
          .timeout(const Duration(seconds: 12));
      if (res.statusCode == 404) return const PlayerStats();
      if (res.statusCode != 200) return null;
      return _statsFrom((jsonDecode(res.body)['fields'] as Map?) ?? {});
    } catch (_) {
      return null;
    }
  }

  /// Saves the run: the best score only changes when it is beaten, the player stats
  /// (games, wins, fastest win, furthest day) are updated every run. Returns true if saved.
  Future<bool> submitScore({required int score, required int day, required bool won}) async {
    final tok = await _token();
    if (tok == null || uid == null) return false;
    try {
      final url = '$_docs/scores/$uid';
      final headers = {'Content-Type': 'application/json', 'Authorization': 'Bearer $tok'};
      final get = await http.get(Uri.parse(url), headers: headers).timeout(const Duration(seconds: 12));
      var old = const PlayerStats();
      if (get.statusCode == 200) {
        old = _statsFrom((jsonDecode(get.body)['fields'] as Map?) ?? {});
      }
      final beats = score > old.bestScore;
      final bScore = beats ? score : old.bestScore;
      final bDay = beats ? day : old.bestScoreDay;
      final bWon = beats ? won : old.bestScoreWon;
      final fastest = won ? (old.fastestWin > 0 ? (day < old.fastestWin ? day : old.fastestWin) : day) : old.fastestWin;
      final base = <String, dynamic>{
        'nickname': {'stringValue': nickname ?? 'Player'},
        'score': {'integerValue': '$bScore'},
        'day': {'integerValue': '$bDay'},
        'won': {'booleanValue': bWon},
      };
      final full = <String, dynamic>{
        ...base,
        'games': {'integerValue': '${old.games + 1}'},
        'wins': {'integerValue': '${old.wins + (won ? 1 : 0)}'},
        'fastestWin': {'integerValue': '$fastest'},
        'maxDay': {'integerValue': '${day > old.longestRun ? day : old.longestRun}'},
      };
      var res = await http
          .patch(Uri.parse(url), headers: headers, body: jsonEncode({'fields': full}))
          .timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) {
        // Old security rules only allow the four basic fields: save just the best score then.
        if (!beats) return false;
        res = await http
            .patch(Uri.parse(url), headers: headers, body: jsonEncode({'fields': base}))
            .timeout(const Duration(seconds: 12));
      }
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<List<ScoreEntry>> fetchTop({int limit = 30}) async {
    if (!configured) throw OnlineException('Online features are not set up yet (see FIREBASE_SETUP.md).');
    try {
      final res = await http
          .post(Uri.parse('$_docs:runQuery'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'structuredQuery': {
                  'from': [
                    {'collectionId': 'scores'}
                  ],
                  'orderBy': [
                    {
                      'field': {'fieldPath': 'score'},
                      'direction': 'DESCENDING'
                    }
                  ],
                  'limit': limit,
                }
              }))
          .timeout(const Duration(seconds: 12));
      if (res.statusCode >= 400) throw OnlineException('Could not load the scores.');
      final list = jsonDecode(res.body) as List;
      final out = <ScoreEntry>[];
      for (final e in list) {
        final doc = (e as Map)['document'];
        if (doc == null) continue;
        final f = doc['fields'] as Map? ?? {};
        final name = (doc['name'] ?? '').toString().split('/').last;
        out.add(ScoreEntry(
          name,
          (f['nickname']?['stringValue'] ?? 'Player').toString(),
          int.tryParse('${f['score']?['integerValue'] ?? 0}') ?? 0,
          int.tryParse('${f['day']?['integerValue'] ?? 0}') ?? 0,
          f['won']?['booleanValue'] == true,
        ));
      }
      return out;
    } on OnlineException {
      rethrow;
    } catch (_) {
      throw OnlineException('No connection. Please try again.');
    }
  }
}
