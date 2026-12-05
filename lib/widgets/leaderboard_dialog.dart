import 'package:material_ui/material_ui.dart' hide Text;
import '../online/online_service.dart';
import 'pixel_ui.dart';

/// Global leaderboard + log in / sign up (email and password).
class LeaderboardDialog extends StatefulWidget {
  /// accountOnly: opened from the "LOG IN / SIGN UP" menu button (no score list).
  const LeaderboardDialog({super.key, this.accountOnly = false});
  final bool accountOnly;

  @override
  State<LeaderboardDialog> createState() => _LeaderboardDialogState();
}

class _LeaderboardDialogState extends State<LeaderboardDialog> {
  final _svc = OnlineService.instance;
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _authView = false;
  bool _signup = false;
  bool _busy = false;
  String? _error;
  PlayerStats? _stats;
  bool _statsLoading = false;
  List<ScoreEntry>? _scores;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _svc.addListener(_onSvc);
    if (widget.accountOnly) {
      _authView = !_svc.signedIn;
      if (_svc.signedIn) _loadStats();
    } else {
      _loadScores();
    }
  }

  void _onSvc() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _svc.removeListener(_onSvc);
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _loadStats() async {
    setState(() => _statsLoading = true);
    final s = await _svc.fetchMyStats();
    if (mounted) {
      setState(() {
        _stats = s;
        _statsLoading = false;
      });
    }
  }

  Widget _statRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13))),
          Text(value, style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.w900, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _accountView() {
    if (!_svc.signedIn) {
      return const Text('Not signed in.', style: TextStyle(color: Colors.white70, fontSize: 14));
    }
    final st = _stats;
    final stats = _statsLoading
        ? const Text('Loading stats...', style: TextStyle(color: Colors.white70, fontSize: 13))
        : st == null
            ? const Text('Could not load your stats (offline?).', style: TextStyle(color: Color(0xFFFF8A80), fontSize: 13))
            : st.games == 0
                ? const Text('No games on the board yet. Finish a run to get stats!',
                    style: TextStyle(color: Colors.white70, fontSize: 13))
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _statRow('Best score', '${st.bestScore}'),
                      _statRow('Best run', st.bestScoreWon ? 'Won on day ${st.bestScoreDay}' : 'Lost on day ${st.bestScoreDay}'),
                      _statRow('Fastest win', st.fastestWin > 0 ? 'Day ${st.fastestWin}' : '-'),
                      _statRow('Furthest day', '${st.longestRun}'),
                      _statRow('Games played', '${st.games}'),
                      _statRow('Wins', '${st.wins}'),
                    ],
                  );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text('Signed in as ${_svc.nickname}',
              maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: kGold, fontSize: 14, fontWeight: FontWeight.w800)),
        ),
        stats,
      ],
    );
  }

  Future<void> _loadScores() async {
    setState(() {
      _scores = null;
      _loadError = null;
    });
    try {
      final s = await _svc.fetchTop();
      if (mounted) setState(() => _scores = s);
    } catch (e) {
      if (mounted) setState(() => _loadError = e.toString());
    }
  }

  Future<void> _submitAuth() async {
    final mail = _email.text.trim();
    final pass = _pass.text;
    if (!OnlineService.validUsername(mail) || pass.length < 6) {
      setState(() => _error = 'Username: 3-16 letters, digits or _ . Password: 6+ characters.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_signup) {
        await _svc.signUp(mail, pass);
      } else {
        await _svc.signIn(mail, pass);
      }
      if (!mounted) return;
      setState(() {
        _busy = false;
        _authView = false;
      });
      _pass.clear();
      if (widget.accountOnly) {
        _loadStats();
        return;
      }
      _loadScores();
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.toString();
        });
      }
    }
  }

  Widget _btn(String label, VoidCallback? onTap, {bool primary = false}) {
    final face = primary ? const Color(0xFFD9A441) : const Color(0xFF4A3C30);
    return PixelPress(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: pixelDeco(onTap == null ? Colors.grey.shade700 : face, border: kInk, bw: 3, shadow: 3),
        child: Text(
          label,
          style: TextStyle(
              color: primary ? const Color(0xFF1C1209) : Colors.white, fontWeight: FontWeight.w900, fontSize: 13),
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String hint, {bool obscure = false, TextInputType? type}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextField(
        controller: c,
        obscureText: obscure,
        keyboardType: type,
        autocorrect: false,
        enableSuggestions: false,
        style: const TextStyle(color: Colors.white, fontSize: 15),
        decoration: InputDecoration(
          isDense: true,
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white38),
          filled: true,
          fillColor: const Color(0xFF17120F),
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          border: const OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: kInk, width: 3)),
          enabledBorder: const OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: kInk, width: 3)),
          focusedBorder: const OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: kGold, width: 3)),
        ),
      ),
    );
  }

  Widget _authForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(_signup ? 'Create an account' : 'Log in',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)),
        const SizedBox(height: 8),
        _field(_email, 'Username'),
        _field(_pass, 'Password (6+ characters)', obscure: true),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(_error!, style: const TextStyle(color: Color(0xFFFF8A80), fontSize: 13)),
          ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _btn(_busy ? 'Please wait...' : (_signup ? 'Sign up' : 'Log in'), _busy ? null : _submitAuth, primary: true),
            _btn(_signup ? 'I have an account' : 'Create account', _busy
                ? null
                : () => setState(() {
                      _signup = !_signup;
                      _error = null;
                    })),
            _btn(widget.accountOnly ? 'Cancel' : 'Back', _busy
                ? null
                : () {
                    if (widget.accountOnly) {
                      Navigator.of(context).pop();
                    } else {
                      setState(() => _authView = false);
                    }
                  }),
          ],
        ),
      ],
    );
  }

  Widget _board() {
    final me = _svc.uid;
    if (widget.accountOnly) return _accountView();
    Widget body;
    if (_loadError != null) {
      body = Text(_loadError!, style: const TextStyle(color: Color(0xFFFF8A80), fontSize: 13));
    } else if (_scores == null) {
      body = const Text('Loading...', style: TextStyle(color: Colors.white70));
    } else if (_scores!.isEmpty) {
      body = const Text('No scores yet. Be the first!', style: TextStyle(color: Colors.white70));
    } else {
      body = Column(
        children: [
          for (int i = 0; i < _scores!.length; i++)
            Container(
              margin: const EdgeInsets.only(bottom: 3),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              color: _scores![i].uid == me ? const Color(0x55D9A441) : const Color(0x33000000),
              child: Row(
                children: [
                  SizedBox(
                    width: 30,
                    child: Text('${i + 1}.',
                        style: TextStyle(
                            color: i == 0 ? kGold : Colors.white70, fontWeight: FontWeight.w900, fontSize: 13)),
                  ),
                  Expanded(
                    child: Text(
                      '${_scores![i].nickname}${_scores![i].won ? '  {star}' : ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text('D${_scores![i].day}',
                      style: const TextStyle(color: Colors.white54, fontSize: 12)),
                  const SizedBox(width: 8),
                  Text('${_scores![i].score}',
                      style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.w900, fontSize: 13)),
                ],
              ),
            ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_svc.signedIn)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text('Signed in as ${_svc.nickname}',
                maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: kGold, fontSize: 13)),
          )
        else
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text('Log in to put your score on the board.', style: TextStyle(color: Colors.white70, fontSize: 13)),
          ),
        body,
        const SizedBox(height: 4),
        const Text('Win = 100000 - 2500 per day + cash - 1500 per knockout.',
            style: TextStyle(color: Colors.white38, fontSize: 12)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return PixelDialog(
      title: Text(widget.accountOnly ? 'ACCOUNT' : 'LEADERBOARD'),
      content: _authView ? _authForm() : _board(),
      actions: _authView
          ? null
          : [
              if (!widget.accountOnly) _btn('Refresh', _loadScores),
              if (_svc.signedIn)
                _btn('Log out', () => _svc.signOut())
              else
                _btn('Log in / Sign up', () => setState(() => _authView = true), primary: true),
              _btn('Close', () => Navigator.of(context).pop()),
            ],
    );
  }
}
