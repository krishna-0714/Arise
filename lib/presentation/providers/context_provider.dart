import 'package:flutter/material.dart';
import '../../domain/models/symbol_model.dart';
import '../../domain/repositories/i_context_repository.dart';
import '../../domain/repositories/i_symbol_repository.dart';
import '../../data/local/offline_queue_db.dart';
import '../../data/sync/ml_sync_manager.dart';
import '../../data/api/ai_service.dart';

enum ContextState { scanning, analyzing, success, error, offline }

class ContextProvider extends ChangeNotifier {
  final IContextRepository _contextRepository;
  final ISymbolRepository _symbolRepository;
  
  String _currentRoom = "Loading Context...";
  ContextState _state = ContextState.scanning;
  String _errorMessage = "";
  List<SymbolModel> _currentSymbols = [];

  String get currentRoom => _currentRoom;
  ContextState get state => _state;
  String get errorMessage => _errorMessage;
  List<SymbolModel> get currentSymbols => _currentSymbols;

  // Static fallback symbols if AI is offline
  final List<SymbolModel> fallbackSymbols = const [
    SymbolModel(id: 'home', label: 'I want to go home', category: 'general'),
    SymbolModel(id: 'help', label: 'I need help', category: 'general'),
    SymbolModel(id: 'eat', label: 'I want food', category: 'needs'),
  ];

  ContextProvider({
    required IContextRepository contextRepository,
    required ISymbolRepository symbolRepository,
  }) : _contextRepository = contextRepository, 
       _symbolRepository = symbolRepository {
    // START_MOD: Removed the destructive 15s Battery Drain Loop
    // The developer will manually trigger `refreshContext()` strategically
    // e.g., on app resume, on screen load, or via pull-to-refresh.
    refreshContext();
  }

  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  // START_MOD: Expose manual context refresh instead of infinite loop
  Future<void> refreshContext() async {
    if (_isDisposed) return;
    await _analyzeCurrentContext();
  }

  Future<void> _analyzeCurrentContext() async {
    try {
      if (_state != ContextState.error) {
         _setState(ContextState.scanning);
      }
     
      final fingerprints = await _contextRepository.scanWifiNetworks();
      
      _setState(ContextState.analyzing);
      
      final room = await _contextRepository.determineCurrentRoom(fingerprints);
      
      if (room != null && room != "Unknown Context") {
        _currentRoom = room;
        
        final allRoomSymbols = await _symbolRepository.getSymbols(roomId: _currentRoom);
        
        // ML INTEGRATION: 2. Query Python backend for personalized predictions
        final predictedIds = await AIService.predictSymbols(
          _currentRoom, 
          DateTime.now().hour, 
          DateTime.now().weekday
        );
        
        if (predictedIds != null && predictedIds.isNotEmpty) {
          allRoomSymbols.sort((a, b) {
            int idxA = predictedIds.indexOf(a.id);
            int idxB = predictedIds.indexOf(b.id);
            if (idxA == -1) idxA = 999;
            if (idxB == -1) idxB = 999;
            return idxA.compareTo(idxB);
          });
        }
        
        _currentSymbols = allRoomSymbols;

        await _contextRepository.saveRoomFingerprints(_currentRoom, fingerprints);
        
        // ML INTEGRATION: 1. Push offline events back to Python Server
        await MLSyncManager.syncOfflineEvents();
        
        _errorMessage = '';
        _setState(ContextState.success);
      } else {
        _currentRoom = "Unknown Room";
        _currentSymbols = fallbackSymbols;
        _errorMessage = "AI could not determine location.";
        _setState(ContextState.error);
      }
    } catch (e) {
      _errorMessage = "Offline. Using Fallback Board.";
      _currentSymbols = fallbackSymbols;
      _setState(ContextState.offline);
    }
  }

  Future<void> recordSymbolTap(SymbolModel symbol) async {
    try {
      // 1: Local App Increment
      await _symbolRepository.incrementUsageCount(symbol.id);
      
      // 2: Write to Local SQLite Offline Queue (for ML sync later)
      await OfflineQueueDB.insertTapEvent(
        symbolId: symbol.id,
        room: _currentRoom,
        timestamp: DateTime.now(),
      );
      debugPrint('Symbol queued for ML sync: ${symbol.id} in $_currentRoom');
    } catch (e) {
      debugPrint('Unable to queue symbol tap for sync: $e');
    }
  }

  void _setState(ContextState newState) {
    if (_isDisposed) return;
    _state = newState;
    notifyListeners();
  }
}
