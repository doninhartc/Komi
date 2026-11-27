import '../../core/constants/app_constants.dart';
import '../enums/enums.dart';

/// Preferências globais do leitor (seções 14.9, 14.10 e RF-039).
class ReaderSettings {
  const ReaderSettings({
    this.readingDirection = ReadingDirection.ltr,
    this.pageMode = PageMode.single,
    this.fitMode = FitMode.page,
    this.volumeKeysEnabled = true,
    this.bubbleZoomEnabled = false,
    this.bubbleZoomMode = BubbleZoomMode.auto,
    this.bubbleZoomSpeed = AppConstants.defaultBubbleZoomSpeed,
    this.enabledCategories = const {
      BubbleCategory.speech,
      BubbleCategory.thought,
      BubbleCategory.narration,
      BubbleCategory.caption,
      BubbleCategory.narrativeText,
    },
  });

  final ReadingDirection readingDirection;

  /// Página única por padrão (RF-007).
  final PageMode pageMode;
  final FitMode fitMode;

  /// Ativado por padrão (RF-012).
  final bool volumeKeysEnabled;

  /// Desativado até ativação explícita (RN-016).
  final bool bubbleZoomEnabled;
  final BubbleZoomMode bubbleZoomMode;

  /// Velocidade contínua de 0 (lenta) a 1 (rápida) (RF-014).
  final double bubbleZoomSpeed;
  final Set<BubbleCategory> enabledCategories;

  ReaderSettings copyWith({
    ReadingDirection? readingDirection,
    PageMode? pageMode,
    FitMode? fitMode,
    bool? volumeKeysEnabled,
    bool? bubbleZoomEnabled,
    BubbleZoomMode? bubbleZoomMode,
    double? bubbleZoomSpeed,
    Set<BubbleCategory>? enabledCategories,
  }) {
    return ReaderSettings(
      readingDirection: readingDirection ?? this.readingDirection,
      pageMode: pageMode ?? this.pageMode,
      fitMode: fitMode ?? this.fitMode,
      volumeKeysEnabled: volumeKeysEnabled ?? this.volumeKeysEnabled,
      bubbleZoomEnabled: bubbleZoomEnabled ?? this.bubbleZoomEnabled,
      bubbleZoomMode: bubbleZoomMode ?? this.bubbleZoomMode,
      bubbleZoomSpeed: (bubbleZoomSpeed ?? this.bubbleZoomSpeed).clamp(
        0.0,
        1.0,
      ),
      enabledCategories: enabledCategories ?? this.enabledCategories,
    );
  }
}
