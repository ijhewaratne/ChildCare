// lib/widgets/symbol_button.dart
// Symbol Button — 80x80dp min tap target, image + label, selected state
// No ripple animation. Container color change only, 100ms.
// Agent: ok-computer (Agent C)

import 'package:flutter/material.dart';

import '../models/symbol_model.dart';

class SymbolButton extends StatefulWidget {
  final AACSymbol symbol;
  final VoidCallback? onTap;
  final bool showAllLabels;

  const SymbolButton({
    super.key,
    required this.symbol,
    this.onTap,
    this.showAllLabels = false,
  });

  @override
  State<SymbolButton> createState() => _SymbolButtonState();
}

class _SymbolButtonState extends State<SymbolButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _pressed = true);
      },
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap?.call();
      },
      onTapCancel: () {
        setState(() => _pressed = false);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        curve: Curves.linear,
        decoration: BoxDecoration(
          color: _pressed ? const Color(0xFFE0F2F1) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: _pressed ? const Color(0xFF00695C) : Colors.black12,
            width: _pressed ? 3 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Symbol image
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: widget.symbol.imagePath != null
                    ? Image.asset(
                        widget.symbol.imagePath!,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildFallbackIcon();
                        },
                      )
                    : _buildFallbackIcon(),
              ),
            ),
            // Label
            Expanded(
              flex: 1,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: widget.showAllLabels
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.symbol.labelSinhala,
                            style: const TextStyle(
                              fontFamily: 'NotoSans',
                              fontSize: 9,
                              color: Colors.black87,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${widget.symbol.labelTamil} · ${widget.symbol.labelEnglish}',
                            style: const TextStyle(
                              fontFamily: 'NotoSans',
                              fontSize: 7,
                              color: Colors.black54,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      )
                    : Text(
                        widget.symbol.labelEnglish,
                        style: const TextStyle(
                          fontFamily: 'NotoSans',
                          fontSize: 11,
                          color: Colors.black87,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFallbackIcon() {
    return Container(
      color: Colors.grey.shade100,
      child: Icon(
        Icons.image_not_supported,
        size: 32,
        color: Colors.grey.shade400,
      ),
    );
  }
}
