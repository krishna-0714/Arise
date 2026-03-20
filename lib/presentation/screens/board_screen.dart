import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/context_provider.dart';
import '../../domain/models/symbol_model.dart';
import '../../data/api/ai_service.dart';

class BoardScreen extends StatefulWidget {
  const BoardScreen({super.key});

  @override
  State<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends State<BoardScreen> {
  final List<SymbolModel> _sentence = [];
  bool _isAnalyzing = false;

  void _addSymbolToSentence(SymbolModel symbol) {
    setState(() {
      _sentence.add(symbol);
    });
    // Still record it for offline ML
    context.read<ContextProvider>().recordSymbolTap(symbol);
  }

  void _removeSymbol(int index) {
    setState(() {
      _sentence.removeAt(index);
    });
  }

  void _clearSentence() {
    setState(() {
      _sentence.clear();
    });
  }

  Future<void> _speakAndAnalyze() async {
    if (_sentence.isEmpty) return;

    setState(() {
      _isAnalyzing = true;
    });

    final String textToSpeak = _sentence.map((s) => s.label).join(' ');

    // 1. Send sentence to Python Sentiment ML Endpoint
    final analysis = await AIService.analyzeSentiment(textToSpeak);

    setState(() {
      _isAnalyzing = false;
      _sentence.clear();
    });

    if (analysis != null && mounted) {
      final bool isDistressed = analysis['is_distressed'] ?? false;
      final String recommendation = analysis['ai_recommendation'] ?? "";
      
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Row(
            children: [
              Icon(
                isDistressed ? Icons.warning_amber_rounded : Icons.check_circle_outline,
                color: isDistressed ? Colors.red : Colors.green,
                size: 28,
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(isDistressed ? 'Distress Detected' : 'All Good!')),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Child communicated: "$textToSpeak"', style: const TextStyle(fontStyle: FontStyle.italic)),
              const SizedBox(height: 16),
              const Text('AI Recommendation:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(recommendation),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Dismiss'),
            )
          ],
        ),
      );
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Spoke: "$textToSpeak" (Analysis offline)')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AutiConnect AAC Board'),
        elevation: 0,
        backgroundColor: Colors.blueAccent, // No purple allowed
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<ContextProvider>().refreshContext(),
          )
        ],
      ),
      backgroundColor: Colors.grey.shade100,
      body: Column(
        children: [
          // 1. Status Bar
          Consumer<ContextProvider>(
            builder: (context, provider, child) => _buildStatusBar(provider),
          ),
          
          // 2. Sentence Strip Component
          _buildSentenceStrip(),
          
          // 3. Main Symbol Grid
          Expanded(
            child: Consumer<ContextProvider>(
              builder: (context, provider, child) => _buildSymbolGrid(provider),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSentenceStrip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.white,
      height: 100,
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400, width: 2),
                borderRadius: BorderRadius.circular(12),
                color: Colors.grey.shade50,
              ),
              child: _sentence.isEmpty
                  ? const Center(
                      child: Text('Tap symbols to build a sentence...', style: TextStyle(color: Colors.grey)),
                    )
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _sentence.length,
                      padding: const EdgeInsets.all(8),
                      itemBuilder: (ctx, idx) {
                        final sym = _sentence[idx];
                        return GestureDetector(
                          onTap: () => _removeSymbol(idx),
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.blueAccent.withValues(alpha: 0.3)),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _SymbolCard.buildFallbackIcon(sym.category, size: 24),
                                const SizedBox(height: 4),
                                Text(sym.label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: _clearSentence,
                icon: const Icon(Icons.backspace_outlined, color: Colors.red),
                tooltip: 'Clear',
              ),
              ElevatedButton.icon(
                onPressed: _isAnalyzing ? null : _speakAndAnalyze,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                icon: _isAnalyzing 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.record_voice_over),
                label: const Text('Speak'),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildStatusBar(ContextProvider provider) {
    Color statusColor;
    IconData statusIcon;

    switch (provider.state) {
      case ContextState.scanning:
      case ContextState.analyzing:
        statusColor = Colors.orange;
        statusIcon = Icons.wifi_find;
        break;
      case ContextState.success:
        statusColor = Colors.green;
        statusIcon = Icons.location_on;
        break;
      case ContextState.error:
      case ContextState.offline:
        statusColor = Colors.redAccent;
        statusIcon = Icons.warning_amber_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      color: statusColor.withValues(alpha: 0.1),
      child: Row(
        children: [
          Icon(statusIcon, color: statusColor, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              (provider.state == ContextState.offline || provider.state == ContextState.error)
                  ? provider.errorMessage 
                  : "AI Context: ${provider.currentRoom}",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: statusColor,
              ),
            ),
          ),
          if (provider.state == ContextState.scanning || provider.state == ContextState.analyzing)
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
        ],
      ),
    );
  }

  Widget _buildSymbolGrid(ContextProvider provider) {
    final symbols = (provider.state == ContextState.offline || provider.state == ContextState.error)
        ? provider.fallbackSymbols
        : provider.currentSymbols;

    if (symbols.isEmpty) {
      return const Center(child: Text('No symbols available.', style: TextStyle(fontSize: 18)));
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // Large buttons for accessibility
        childAspectRatio: 1.0,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: symbols.length,
      itemBuilder: (context, index) {
        final symbol = symbols[index];
        return _SymbolCard(
          symbol: symbol,
          onTap: () => _addSymbolToSentence(symbol),
        );
      },
    );
  }
}

class _SymbolCard extends StatelessWidget {
  final SymbolModel symbol;
  final VoidCallback onTap;

  const _SymbolCard({required this.symbol, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade300, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildSymbolImage(symbol),
            const SizedBox(height: 16),
            Text(
              symbol.label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSymbolImage(SymbolModel symbol) {
    if (symbol.imageUrl != null && symbol.imageUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          symbol.imageUrl!,
          width: 64,
          height: 64,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => buildFallbackIcon(symbol.category),
        ),
      );
    }
    return buildFallbackIcon(symbol.category);
  }

  static Widget buildFallbackIcon(String category, {double size = 64}) {
    final IconData icon;
    final Color color;
    switch (category) {
      case 'needs':
        icon = Icons.restaurant_rounded;
        color = Colors.orange;
        break;
      case 'emergency':
        icon = Icons.warning_amber_rounded;
        color = Colors.red;
        break;
      default:
        icon = Icons.chat_bubble_outline_rounded;
        color = Colors.blueAccent;
    }
    return Icon(icon, size: size, color: color);
  }
}
